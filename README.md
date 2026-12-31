# Motor insurance pricing

How much should an insurer charge each driver? This project uses about 678,000 French motor insurance policies to look at who claims most often and what those claims cost.

**Status:** Stage 1 (cleaning and exploring the data) is finished. Pricing models come next.

## Main findings

Where a finding gives a range, the lower number uses every reported claim and the higher number uses only claims with a known amount. See [Checking the biggest decision](#checking-the-biggest-decision).

- **City drivers cost more because they claim more often, not because each claim costs more.** Drivers in area E claim 1.5 to 1.8 times as often as drivers in rural area A, but their average claim is slightly lower.
- **Young drivers claim most.** Drivers aged 18 to 20 claim 2.5 to 3.2 times as often as the average driver.
- **Past claims are a strong signal.** Drivers with a bonus-malus score above 100 claim 4.7 to 6.8 times as often as those with the best score of 50. (Bonus-malus is the French no-claims score. Lower is better.)
- **A few claims make up a lot of the cost.** The 10 largest are 0.04% of all claims but 15.6% of the total cost.

![Bar chart of claim frequency by driver age. Drivers aged 18 to 20 are far above the average, and drivers aged 21 to 25 are also above it.](age-chart.png)

![Bar chart of claim frequency by bonus-malus score. Claims rise at every step from a score of 50 to scores above 100.](bonus-malus-chart.png)

The charts and the table below use only claims with a known amount.

| Area | Claims per year of cover | Average claim (capped) | Claim cost per year of cover |
|---|---|---|---|
| A (rural) | 0.054 | €1,991 | €108 |
| B | 0.061 | €1,807 | €111 |
| C | 0.068 | €1,782 | €121 |
| D | 0.084 | €1,906 | €160 |
| E | 0.096 | €1,917 | €184 |
| F (city centre) | 0.095 | €1,505 | €143 |

Across all policies there are 0.074 claims per year of cover. Area F has only 774 claims, so its average is less certain.

## Data decisions

| Issue | What I did | Why |
|---|---|---|
| 9,116 policies report a claim but have no claim amount | Treated them as having no claim | Claim frequency and claim cost are then based on the same claims. This makes frequency lower than reported, and affects some groups more than others (see below). |
| Some policies have more than one claim | Added up the amounts for each policy before joining the tables | Joining first would repeat those policies and count their cover twice. |
| 195 claims (0.7%) belong to 6 policies that aren't in the policy table | Left them out of comparisons between drivers | There are no driver details for them. |
| A few claims are extremely large, up to €4.1 million | Capped each claim at €100,000 | This affects only 42 claims. The 17.7% of cost above the cap is to be shared across all policies. I also compared caps of €10,000, €50,000 and €500,000. |
| One policy has 16 claims | Kept it | It has almost no effect on the overall frequency. I'll test its effect on the model in Stage 2. |
| Some policies show more than one year of cover, up to 2.01 years | Left them as recorded | I haven't corrected these yet. I'll test limiting them to one year in Stage 2. |
| `Density` and `Area` overlap almost completely (Spearman correlation 0.98) | Will leave `Density` out of the first model | `Area` has six groups and is easier to explain. |

## Checking the biggest decision

About 27% of the policies that report a claim have no claim amount. I counted these as no claim, then checked whether that was fair to every group. It wasn't: it removed 33% of area A's policies with a claim but only 22% of area E's.

| Comparison | All reported claims | Claims with an amount |
|---|---|---|
| Area E compared with area A | 1.5 times | 1.8 times |
| Area F compared with area A | 1.7 times | 1.8 times |
| Ages 18 to 20 compared with average | 2.5 times | 3.2 times |
| Ages 71 to 100 compared with average | 1.0 times | 0.8 times |
| Bonus-malus above 100 compared with 50 | 4.7 times | 6.8 times |

City drivers, young drivers and drivers with a high bonus-malus score claim more often either way, but the gaps are smaller when every reported claim is counted. Drivers over 70 look safer than average only after the clean-up. I'll test both versions in the frequency model.

## Limitations

- The three largest claims all came from drivers aged 18 to 20, so the cap may understate how severe young drivers' accidents are.
- About 40% of claims are one of four fixed amounts. This limits how well driver and car details can explain claim cost.
- These comparisons look at one factor at a time. Age and bonus-malus overlap, so their separate effects aren't clear yet.
- The data doesn't state its calendar year, so the amounts can't be adjusted to today's prices.

## Files

- `01_explore.ipynb`: the full analysis, with charts
- `queries.sql`: the three SQL queries used in the notebook

## Data

The dataset is freMTPL2 (French motor third-party liability). The notebook downloads it from OpenML: [policies](https://www.openml.org/d/41214) and [claim amounts](https://www.openml.org/d/41215). It isn't stored in this repository.

## How to run it

```
pip install pandas scikit-learn matplotlib notebook
jupyter notebook 01_explore.ipynb
```

Then choose **Run All Cells**. The first run needs an internet connection and may take a few minutes.

## Next steps

1. Build a Poisson GLM for claim frequency and a Gamma GLM for claim cost
2. Compare them with a machine learning model
3. Write a short pricing recommendation
