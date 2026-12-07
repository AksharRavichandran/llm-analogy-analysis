# Vocabulary familiarity, abstractness, and verbal analogy accuracy

Akshar Ravichandran, Jason Perez, and Ethan Park

Does human accuracy improve more steeply with vocabulary familiarity than LLM accuracy on the same verbal analogies? We also test whether the human–model accuracy gap varies with lexical abstractness.

## Results

The matched comparison gave no clear evidence that human accuracy was more sensitive to familiarity than model accuracy. The estimates varied in direction, and all three 95% intervals included zero. The estimated abstractness differences were also uncertain.

| Model | Accuracy | Familiarity slope difference (95% CI) | Abstractness slope difference (95% CI) |
|---|---:|---:|---:|
| Humans | 83.4% | | |
| Gemma 4 E4B | 83.3% | +1.8 [−4.1, +7.8] | −0.4 [−8.7, +7.9] |
| Llama 3.2 | 75.4% | −1.5 [−9.4, +6.4] | −1.2 [−10.5, +8.1] |
| Qwen2.5-Coder 7B | 83.8% | +0.9 [−3.5, +5.4] | −3.4 [−9.1, +2.3] |

Accuracy uses all 120 variants. Slope differences are human minus model, in percentage points per standard deviation, and use 103 variants with complete lexical ratings. Mean familiarity ranged from 5.95 to 7.00 on the seven-point scale. A broader familiarity range and matched human and model presentation would be needed to assess how performance changes on genuinely unfamiliar words.

In the abstract, describe [Liu et al. (2026)](https://arxiv.org/abs/2603.19066v2) as linking higher ratings of LLM-generated analogy completions to lower-frequency **completion words** and closer parallelogram alignment. The present study examines vocabulary displayed in forced-choice items and measures accuracy against the answer key.

## Data

- **Matched comparison.** The [Jones et al. (2022) study](https://doi.org/10.3758/s13423-022-02062-8) provides [item-level human accuracy](https://osf.io/s4k63/) from 241 undergraduates. The workbook contains 60 English analogy stems with two distractor variants per stem. Each participant saw one variant of each stem. The models saw both variants as separate questions, each in both answer orders.
- **Pilot.** The [Webb et al. (2023) UCLA VAT archive](https://github.com/taylorwwebb/emergent_analogies_LLM/tree/main/UCLA_VAT) contains 80 analogies, archived GPT-3 predictions, and relation-level scores for 57 people. The script uses the archived presentation order to align GPT-3 predictions to items and checks the alignment against the released prompt history. The human workbook supports overall and relation-level summaries.
- **Lexical norms.** Familiarity uses the probability-weighted GPT-4 estimates from the full [Brysbaert et al. (2025) release](https://osf.io/c2yef/). Abstractness is six minus the mean of the human concreteness ratings from [Brysbaert, Warriner, and Kuperman (2014)](https://doi.org/10.3758/s13428-013-0403-5). Both measures average the three stem words and the two answer choices. The analysis also checks minimum familiarity and the proportion of human raters who recognized each word. Matching uses case-insensitive spellings, averaging any repeated norm entries with the same normalized spelling. Each measure requires a rating for every term.

## Analysis

For each model, subtract model accuracy averaged over the two answer positions from published human accuracy on the same variant. Regress this gap on standardized familiarity and abstractness while controlling for the full relation × semantic distance × distractor salience design. A positive familiarity slope means the human advantage increases as words become more familiar. A positive abstractness slope means that advantage increases as words become more abstract. Slopes are in accuracy units per one standard deviation of the predictor, and 95% intervals cluster on the 60 shared stems. The per-model and human-only regressions use the same controls. The analysis weights variants equally and uses complete cases for the predictors in each regression.

These are exploratory comparisons with aggregate human responses. The intervals quantify variation across stems conditional on the published human accuracies. The human experiment used timed, sequential displays, and the local models received the stem and both options together in an isolated prompt. The archived GPT-3 results also used a different protocol based on candidate log probabilities and prior context. The Jones stimuli were selected to use highly familiar vocabulary, so the results characterize a restricted familiarity range. Public benchmarks may have appeared in model training material.

Each local model received a fresh forced-choice prompt at temperature zero. The scored output accepts a bare number, a verbatim choice word, or a number paired consistently with that choice word. Unscorable answers count as incorrect. Raw responses and model digests are retained.

## Reproduce

Install the dependencies with `python3 -m pip install -r requirements.txt`. The input workbooks and the UCLA archive are under `data/`.

```sh
python3 study.py --dataset ucla
python3 study.py --dataset jones
```

The notebook runs both analyses using the saved model responses. To collect new responses, start Ollama locally and pass the model tags explicitly. The runner resumes saved item and answer-order combinations for each model digest. Use a single runner per dataset.

```sh
python3 study.py --dataset jones --models llama3.2:latest qwen2.5-coder:7b gemma4:e4b
```

The Jones outputs are in `outputs/jones/`, including the joined item table, norm coverage diagnostics, raw and scored model responses, regression estimates, matched human-minus-model slopes, and the accuracy figure. UCLA pilot outputs are directly under `outputs/`.
