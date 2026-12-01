# Metagenomics-Pipeline-Suite

Analysis pipelines for qPCR and nanopore metagenomics data.

| Folder | What it does |
|---|---|
| [`ascites_qPCR_pipeline`](ascites_qPCR_pipeline) | Takes qPCR machine `.csv` exports, rearranges Cq values, calculates mean and SD, runs Wilcoxon rank-sum tests and plots the results (R). |
| [`fecal-assortment-pipeline`](fecal-assortment-pipeline) | Takes EPI2ME (wf-metagenomics) abundance tables, calculates relative abundance (RA) per species and sorts by a user-defined RA cutoff (Python). |
| [`fecal-visualisation-pipeline`](fecal-visualisation-pipeline) | Takes the `.csv` output of the assortment pipeline and visualises relative abundance as bar plots and stacked plots (R). |

## Workflow (fecal samples)

EPI2ME abundance table → `fecal-assortment-pipeline` → `fecal-visualisation-pipeline`
