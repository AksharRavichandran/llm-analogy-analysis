"""Prepare UCLA VAT data and run the lexical pilot from the archived materials."""
import argparse
import csv
import re
from io import BytesIO
from pathlib import Path
from zipfile import ZipFile

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import requests
import statsmodels.formula.api as smf

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
OUT = ROOT / "outputs"
TERMS = ["A", "B", "C", "D", "foil"]
ARCHIVE = DATA / "emergent_analogies_LLM-main.zip"
VAT = "emergent_analogies_LLM-main/UCLA_VAT/"


def normalize(words):
    return words.astype("string").str.strip().str.casefold()


def load_ucla(out):
    with ZipFile(ARCHIVE) as archive:
        items = pd.read_excel(BytesIO(archive.read(VAT + "UCLA_VAT.xlsx")))
        people = pd.read_excel(BytesIO(archive.read(VAT + "UCLA_VAT_ind_subj_data.xlsx")))
        with np.load(BytesIO(archive.read(VAT + "UCLA_VAT_results.npz"))) as results:
            items["relation"] = items.pop("Relation").ffill().str.lower().replace({"category members": "category"})
            order = results["prob_order"]
            assert np.array_equal(np.sort(order), np.arange(len(items)))
            for relation in items.relation.unique():
                indices = order[items.relation.iloc[order].to_numpy() == relation]
                items.loc[indices, "archived_correct"] = results[relation].astype(int)
            context = results["context"].item().split("\n\n")
            expected = items.iloc[order]
            answers = expected["D"].where(expected.archived_correct.eq(1), expected["D'"])
            reconstructed = expected.A + " : " + expected.B + " :: " + expected.C + " : " + answers
            assert reconstructed.tolist() == context
    humans = people.dropna(how="all").melt(var_name="relation", value_name="percent_correct")
    human_summary = humans.groupby("relation").percent_correct.agg(["count", "mean", "std"])
    baseline = items.groupby("relation").archived_correct.agg(["count", "sum", "mean"])
    summary = human_summary.join(baseline, lsuffix="_humans", rsuffix="_gpt3")
    summary.to_csv(out / "relation_summary.csv")
    print(summary.round(2).to_string())
    return items.rename(columns={"D'": "foil"})


def load_jones():
    workbook = pd.read_excel(DATA / "jones_item_accuracy.xlsx", header=None, skiprows=1)
    variants = []
    for offset, salience in [(0, "High"), (10, "Low")]:
        rows = workbook.iloc[:, offset:offset + 10].copy()
        rows.columns = ["relation", "distance", "salience", "pair", "C", "D",
                        "foil", "stem", "human_accuracy", "rt"]
        rows = rows.dropna(subset=["pair"])
        assert len(rows) == 60 and rows.salience.eq(salience).all()
        rows[["A", "B"]] = rows.pop("pair").str.split(" : ", n=1, expand=True)
        for term in TERMS:
            rows[term] = normalize(rows[term])
        rows["stem_id"] = np.arange(1, len(rows) + 1)
        variants.append(rows[["stem_id", "relation", "distance", "salience", *TERMS, "human_accuracy"]])
    stem_columns = ["relation", "distance", "A", "B", "C", "D"]
    assert variants[0][stem_columns].equals(variants[1][stem_columns])
    items = pd.concat(variants, ignore_index=True)
    assert items.human_accuracy.between(0, 1).all()
    return items


def prepare(items, out):
    items.insert(0, "item_id", np.arange(1, len(items) + 1))

    familiarity_path = next(DATA.glob("*/Full list GPT4 estimates familiarity*.xlsx"))
    familiarity = pd.read_excel(familiarity_path, usecols=["Word", "GPT_Fam_probs"])
    concreteness = pd.read_excel(
        DATA / "Concreteness_ratings_Brysbaert_et_al_BRM.xlsx",
        usecols=["Word", "Conc.M", "Percent_known"],
    )
    coverage = []
    for norms, column, label in [
        (familiarity, "GPT_Fam_probs", "familiarity"),
        (concreteness, "Conc.M", "concreteness"),
        (concreteness, "Percent_known", "percent_known"),
    ]:
        # Average valid entries sharing a normalized spelling.
        lookup = norms.groupby(normalize(norms.Word))[column].mean()
        role_columns = []
        for term in TERMS:
            name = f"{label}_{term}"
            items[name] = normalize(items[term]).map(lookup)
            role_columns.append(name)
            for missing in items.loc[items[name].isna(), ["item_id", term]].itertuples(index=False, name=None):
                coverage.append((label, term, *missing))
        items[label] = items[role_columns].mean(axis=1, skipna=False)
    items["abstractness"] = 6 - items.concreteness
    items["familiarity_min"] = items[[f"familiarity_{term}" for term in TERMS]].min(axis=1, skipna=False)

    pd.DataFrame(coverage, columns=["norm", "role", "item_id", "word"]).to_csv(
        out / "missing_norms.csv", index=False
    )
    items.to_csv(out / "items.csv", index=False)
    print("Complete item norm coverage:", items[["familiarity", "abstractness", "percent_known"]].count().to_dict())
    return items


def evaluate(items, models, out):
    """Evaluate isolated forced-choice prompts with counterbalanced answer positions."""
    destination = out / "ollama_responses.csv"
    columns = ["model", "digest", "item_id", "order", "response", "correct"]
    with requests.Session() as session:
        base = "http://127.0.0.1:11434"
        response = session.get(base + "/api/tags", timeout=10)
        response.raise_for_status()
        installed = {entry["name"]: entry["digest"] for entry in response.json()["models"]}
        saved = pd.read_csv(destination, keep_default_na=False) if destination.exists() else pd.DataFrame(columns=columns)
        completed = set(zip(saved.model, saved.digest, saved.item_id, saved.order))
        with destination.open("a", newline="") as handle:
            writer = csv.writer(handle)
            if handle.tell() == 0:
                writer.writerow(columns)
            for model in models:
                digest = installed[model]
                for item in items.itertuples(index=False):
                    for order, options in enumerate([(item.D, item.foil), (item.foil, item.D)]):
                        if (model, digest, item.item_id, order) in completed:
                            continue
                        prompt = (
                            "Choose the word that completes the analogy. Reply with only 1 or 2.\n"
                            f"{item.A} is to {item.B} as {item.C} is to what?\n"
                            f"1. {options[0]}\n2. {options[1]}\nAnswer:"
                        )
                        reply = session.post(base + "/api/generate", json={
                            "model": model, "prompt": prompt, "stream": False, "think": False,
                            "options": {"temperature": 0, "seed": 2307, "num_predict": 32},
                        }, timeout=180)
                        reply.raise_for_status()
                        raw = reply.json()["response"]
                        choice = raw.strip()
                        writer.writerow([model, digest, item.item_id, order, raw, int(choice == str(order + 1))])
                        handle.flush()
                print(f"Completed {model}", flush=True)


def score_response(raw, first, second):
    """Recognize a choice number, an option word, or a consistent number-word pair."""
    response = str(raw).strip().casefold().rstrip(".")
    options = (first.casefold(), second.casefold())
    if response in ("1", "2"):
        return int(response)
    if response in options:
        return options.index(response) + 1
    numbered = re.fullmatch(r"([12])[.)]\s*(.+)", response)
    if numbered:
        choice = int(numbered[1])
        if numbered[2] == options[choice - 1]:
            return choice
    return None


def analyze(items, out):
    matched = "human_accuracy" in items
    analyses = [] if matched else [("Archived GPT-3", items.assign(correct=items.archived_correct))]
    destination = out / "ollama_responses.csv"
    if destination.exists():
        responses = pd.read_csv(destination, keep_default_na=False)
        expected_pairs = pd.MultiIndex.from_product([items.item_id, [0, 1]])
        scored_runs = []
        for (model, digest), trials in responses.groupby(["model", "digest"]):
            pairs = pd.MultiIndex.from_frame(trials[["item_id", "order"]])
            if len(pairs) != len(expected_pairs) or set(pairs) != set(expected_pairs):
                print(f"{model}: partial run ({len(trials)} responses)")
                continue
            trials = trials.merge(items, on="item_id").rename(columns={"correct": "strict_correct"})
            trials["choice"] = [
                score_response(raw, key, foil) if order == 0 else score_response(raw, foil, key)
                for raw, key, foil, order in zip(trials.response, trials.D, trials.foil, trials.order)
            ]
            trials["correct"] = trials.choice.eq(trials.order + 1).astype(int)
            invalid = trials.choice.isna().sum()
            print(f"{model}: {invalid} unscorable responses counted as incorrect")
            scored_runs.append(trials[["model", "digest", "item_id", "order", "response", "choice", "correct"]])
            per_variant = trials.groupby("item_id", as_index=False).correct.mean()
            analyses.append((f"{model} ({digest[:8]})", items.merge(per_variant, on="item_id")))
        if scored_runs:
            pd.concat(scored_runs).to_csv(out / "scored_responses.csv", index=False)
    estimates = []
    figure, axes = plt.subplots(1, 2, figsize=(10, 4), layout="constrained", sharey=True)
    if matched:
        analyses.insert(0, ("Humans", items.assign(correct=items.human_accuracy)))
    contrasts = []
    for label, trials in analyses:
        print(f"{label}: {trials.correct.mean():.1%} across {len(trials)} variants")
        for predictor in ["familiarity", "familiarity_min", "percent_known"]:
            model_data = trials.dropna(subset=[predictor, "abstractness"]).copy()
            controls = ["relation", "distance", "salience"] if matched else ["relation"]
            for control in controls:
                model_data[control] = model_data[control].astype("category")
            for name in [predictor, "abstractness"]:
                model_data[name] = (model_data[name] - model_data[name].mean()) / model_data[name].std()
            design = " * ".join(controls)
            covariates = f"{predictor} + abstractness + {design}"
            cluster = model_data.stem_id if matched else model_data.item_id
            fit = smf.ols(f"correct ~ {covariates}", data=model_data).fit(
                cov_type="cluster", cov_kwds={"groups": cluster}, use_t=True
            )
            for term in [predictor, "abstractness"]:
                estimates.append((label, predictor, term, len(model_data), model_data.item_id.nunique(),
                                  fit.params[term], *fit.conf_int().loc[term]))
            if matched and label != "Humans":
                model_data["gap"] = model_data.human_accuracy - model_data.correct
                difference = smf.ols(f"gap ~ {covariates}", data=model_data).fit(
                    cov_type="cluster", cov_kwds={"groups": cluster}, use_t=True
                )
                for term in [predictor, "abstractness"]:
                    contrasts.append((label, predictor, term, len(model_data), model_data.item_id.nunique(),
                                      difference.params[term], *difference.conf_int().loc[term]))
        per_item = trials
        for ax, predictor in zip(axes, ["familiarity", "abstractness"]):
            data = per_item.dropna(subset=[predictor]).copy()
            data["quartile"] = pd.qcut(data[predictor], 4, duplicates="drop")
            curve = data.groupby("quartile", observed=True)[[predictor, "correct"]].mean()
            ax.plot(curve[predictor], curve.correct, marker="o", label=label)
    for ax, xlabel in zip(axes, ["Mean GPT-4 familiarity", "Mean abstractness (6 − concreteness)"]):
        ax.set(xlabel=xlabel, ylim=(0, 1.04))
        ax.spines[["top", "right"]].set_visible(False)
        ax.grid(axis="y", alpha=.2)
    axes[0].set_ylabel("Mean accuracy by item quartile")
    axes[1].legend(frameon=False, fontsize=8)
    figure.savefig(out / "figures" / ("matched_accuracy.png" if matched else "lexical_pilot.png"), dpi=180)
    table = pd.DataFrame(estimates, columns=[
        "model", "familiarity_measure", "term", "trials", "items", "slope", "ci_low", "ci_high"
    ])
    table.to_csv(out / "estimates.csv", index=False)
    print(table.round(3).to_string(index=False))
    if matched:
        differences = pd.DataFrame(contrasts, columns=table.columns)
        differences.to_csv(out / "human_minus_model_slopes.csv", index=False)
        print(differences.round(3).to_string(index=False))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--models", nargs="+", help="Installed Ollama model tags to evaluate")
    parser.add_argument("--reuse-items", action="store_true", help="Use the previously prepared item table")
    parser.add_argument("--dataset", choices=["ucla", "jones"], default="ucla")
    args = parser.parse_args()
    out = OUT / "jones" if args.dataset == "jones" else OUT
    (out / "figures").mkdir(parents=True, exist_ok=True)
    if args.reuse_items:
        items = pd.read_csv(out / "items.csv")
    else:
        items = prepare(load_jones() if args.dataset == "jones" else load_ucla(out), out)
    if args.models:
        evaluate(items, args.models, out)
    analyze(items, out)


if __name__ == "__main__":
    main()
