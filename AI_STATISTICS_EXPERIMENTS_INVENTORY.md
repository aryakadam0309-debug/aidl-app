# AI-DL Virtual Lab: AI & Statistics Experiments Inventory

## Document Purpose
This document provides a comprehensive technical inventory of ALL implemented AI (Artificial Intelligence) and Statistics (ST) experiment simulations from the AI-DL Virtual Lab website source code. Each experiment is analyzed in detail to understand its educational goals, algorithms, user interactions, and technical implementation.

**Source:** `C:\Users\Arya\Downloads\ai-dl-virtual-lab-website`

---

## Table of Contents

### Statistics Experiments (ST-1 to ST-8)
1. [ST-1: Probability Distributions](#st-1-probability-distributions)
2. [ST-2: Sampling Distribution and Central Limit Theorem](#st-2-sampling-distribution-and-central-limit-theorem)
3. [ST-3: Hypothesis Testing](#st-3-hypothesis-testing)
4. [ST-4: Bootstrap and Permutation Testing](#st-4-bootstrap-and-permutation-testing)
5. [ST-5: Bayesian Inference with Beta Distributions](#st-5-bayesian-inference-with-beta-distributions)
6. [ST-6: Statistical Quality Control & Shewhart Charts](#st-6-statistical-quality-control--shewhart-charts)
7. [ST-7: Design of Experiments](#st-7-design-of-experiments)
8. [ST-8: Time Series Analysis and ARIMA](#st-8-time-series-analysis-and-arima)

### AI Experiments (AI-2, AI-3, AI-4, AI-7)
1. [AI-2: Constraint Satisfaction Problems](#ai-2-constraint-satisfaction-problems)
2. [AI-3: Fuzzy Logic Simulator](#ai-3-fuzzy-logic-simulator)
3. [AI-4: Genetic Algorithm and TSP](#ai-4-genetic-algorithm-and-tsp)
4. [AI-7: Pose Estimation with PoseNet](#ai-7-pose-estimation-with-posenet)

---

## STATISTICS EXPERIMENTS

## ST-1: Probability Distributions

### Location
- **Main File:** `components/simulations/st1/st1sim.tsx`
- **Supporting Files:** 
  - `distributions.ts` (distribution definitions)
  - `statsMath.ts` (mathematical functions)
  - `canvasVisualizer.tsx` (chart rendering)
  - `types.ts` (TypeScript types)

### Algorithm/Method
Interactive visualization of four fundamental probability distributions:
1. **Normal Distribution** - Gaussian bell curve
2. **Binomial Distribution** - Discrete coin flip outcomes
3. **Poisson Distribution** - Event counts in time intervals
4. **Exponential Distribution** - Waiting times between events

### Key Inputs & Parameters

#### Normal Distribution
- **μ (mu)** - Centre/mean: Range -5 to 5, step 0.1
- **σ (sigma)** - Spread/standard deviation: Range 0.2 to 3, step 0.1
- **a** - Interval start: Range -8 to 8, step 0.1
- **b** - Interval end: Range -8 to 8, step 0.1

#### Binomial Distribution
- **n** - Number of coins/trials: Range 1 to 50, step 1
- **p** - Probability of success: Range 0 to 1, step 0.05
- **k** - Number of successes: Range 0 to n, step 1

#### Poisson Distribution
- **λ (lambda)** - Average count/rate: Range 0.5 to 15, step 0.5
- **k** - Count wanted: Range 0 to max (dynamic based on λ), step 1

#### Exponential Distribution
- **λ (lambda)** - Rate parameter: Range 0.1 to 3, step 0.1
- **x** - Waiting time: Range 0 to max (dynamic), step 0.1

### Interactive Controls
- **Distribution selector** - Dropdown to switch between distributions
- **Parameter sliders** - Real-time adjustment with live value display
- **Automatic normalization** - Ensures valid parameter ranges (e.g., b ≥ a)

### Visualizations

#### Normal & Exponential
- **Smooth probability density curves** (PDF)
- **Shaded area** representing probability P(a < X ≤ b)
- **Mean marker** showing expected value
- **X-axis:** value range, **Y-axis:** density f(x)

#### Binomial & Poisson
- **Bar charts** showing probability mass function (PMF)
- **Highlighted bar** for selected k value
- **Mean marker** showing expected value
- **X-axis:** discrete outcomes, **Y-axis:** P(X = k)

### Mathematical Calculations

#### Normal Distribution
```
P(a < X ≤ b) = F(b) − F(a)
Mean = μ
Variance = σ²
```
- Uses cumulative distribution function (CDF)
- Displays F(b), F(a), and their difference

#### Binomial Distribution
```
P(X=k) = C(n,k) × p^k × (1−p)^(n−k)
Mean = np
Variance = np(1−p)
```
- Calculates combination C(n,k)
- Shows step-by-step computation

#### Poisson Distribution
```
P(X=k) = e^(−λ) × λ^k / k!
Mean = λ
Variance = λ
```
- Exponential and factorial calculations
- Formats large numbers appropriately

#### Exponential Distribution
```
P(X > x) = e^(−λx)
Mean = 1/λ
Variance = 1/λ²
```
- Calculates survival probability
- Shows intermediate steps

### Expected Outputs
- **Real-time probability calculations** with 4 decimal precision
- **Dynamic visualizations** that update instantly
- **Parameter validation** preventing invalid configurations
- **Educational context** with formula display and interpretation
- **Accessible charts** with ARIA labels and descriptions

### Educational Value
- Demonstrates relationship between parameters and shape
- Shows difference between discrete and continuous distributions
- Illustrates practical applications (heights, coin flips, call centers, waiting times)
- Reinforces understanding of mean, variance, and probability calculations

---

## ST-2: Sampling Distribution and Central Limit Theorem

### Location
- **Main File:** `components/simulations/st2/st2sim.tsx`
- **Supporting Files:**
  - `cltMath.ts` (sampling mathematics)
  - `populationPlot.tsx` (population visualization)
  - `samplingPlot.tsx` (sampling distribution visualization)
  - `types.ts` (definitions)

### Algorithm/Method
Demonstrates the Central Limit Theorem by:
1. Drawing random samples from various population distributions
2. Computing sample means
3. Building sampling distribution of means
4. Comparing empirical results to theoretical predictions

### Key Inputs & Parameters

#### Population Selection
- **Skewed (Exponential)** - μ=1, σ=1, skewness=2.0
- **Uniform** - Even distribution across range
- **Bimodal** - Two distinct peaks

#### Sample Size (n)
- **Options:** 2, 5, 10, 25, 30, 50, 100, 120
- **Purpose:** Shows how larger samples → better normality

#### Sampling Controls
- **Draw 1 Sample** - Single sample with individual data points
- **+100 Samples** - Batch addition
- **+1,000 Samples** - Large batch
- **Stream Samples** - Continuous animation (120ms interval)
- **Reset Data** - Clear all collected samples

#### Display Options
- **Show Theoretical N(μ, σ/√n) Curve** - Overlay normal approximation
- **Preset Scenarios** - Pre-configured demonstrations

### Interactive Controls

#### Guided Scenarios
1. **Small Sample from Skewed Population** (n=2)
2. **Moderate Sample** (n=30)
3. **Large Sample** (n=120)
4. **Uniform Baseline**

### Visualizations

#### Population Distribution Plot
- **Histogram** of underlying population
- **Highlighted data points** from last sample
- **True population mean** marker
- Shows raw, non-normal shape

#### Sampling Distribution Plot
- **Histogram** of collected sample means
- **Theoretical normal curve** overlay (optional)
- **Mean of means** marker
- **Standard error bands**
- Shows emergence of normality

### Mathematical Calculations

#### Core Theory
```
E[X̄] = μ
SE = σ / √n
Z = (X̄ − μ) / (σ / √n) → Normal(0,1) as n→∞
Skewness reduction: population_skewness / √n
```

#### Live Metrics Display
1. **Population Mean (μ)** - True process mean
2. **Empirical Mean (X̄̄)** - Average of sample means
3. **Theoretical SE (σ/√n)** - Expected spread
4. **Empirical SE (sₓ̄)** - Measured spread
5. **Skewness Reduction** - Pop → Predicted → Observed

### Expected Outputs
- **Real-time histogram updates** as samples accumulate
- **Convergence to normality** visible over many samples
- **Standard error matching** between theory and practice
- **Skewness reduction** demonstration
- **Sample counter** (up to 2,500 samples max)

### Educational Value
- **Law of Large Numbers** vs **Central Limit Theorem** distinction
- Shows CLT works regardless of population shape
- Demonstrates SE = σ/√n relationship
- Illustrates "to halve SE, need 4× sample size"
- Provides worked examples matching syllabus

---

## ST-3: Hypothesis Testing

### Location
- **Main File:** `components/simulations/st3/st3sim.tsx`
- **Supporting Files:**
  - `hypothesisMath.ts` (statistical tests)
  - `steps.ts` (workflow copy and logic)
  - `populationGrid.tsx` (town visualization)
  - `sampleTray.tsx` (sample display)
  - `richText.tsx` (formatted text)
  - `types.ts`

### Algorithm/Method
Interactive 5-step hypothesis testing workflow using proportion z-test:

**Step 1:** Claim - "Half prefer tea" (H₀: p = 0.5)
**Step 2:** Take a Sample - Random sampling from population
**Step 3:** Make Your Call - Student prediction before seeing result
**Step 4:** Reveal Truth - Show actual population
**Step 5:** Repeat 100 Times - Study Type I/II error rates

### Key Inputs & Parameters

#### Town Selection
- **Café is Wrong** - 65% prefer tea (260/400)
- **Café is Right** - 50% prefer tea (200/400)

#### Sample Size Options
- **n = 10, 20, 50, 100**
- Bigger samples → more statistical power

#### Strictness (Significance Level α)
- **Easygoing** - α = 0.10 (10%)
- **Normal** - α = 0.05 (5%)
- **Strict** - α = 0.01 (1%)

### Interactive Controls

#### Step-by-Step Workflow
1. **Let's test it** - Begin experiment
2. **Ask them** - Draw random sample
3. **Ask a new group** - Re-sample
4. **I doubt the claim / I still believe it** - User prediction
5. **Check my call** - Calculate p-value
6. **Show the real town** - Reveal truth
7. **Run 100 studies** - Automated repetition

#### Animation Controls
- **Slow animation** for educational pacing (40 FPS)
- **Respects prefers-reduced-motion** accessibility
- **Progressive reveal** of statistics

### Visualizations

#### Population Grid (400 people)
- **400 dots** representing entire town
- **Color coding:**
  - Blue = Prefers tea
  - Brown = Prefers coffee
  - Gray = Not asked yet
  - Ringed = In current sample
- **Interactive:** Tap/click to inspect individual

#### Sample Tray
- **Selected individuals** from sample
- **Tea count** display
- **Proportion** calculation

#### Surprise Meter (p-value)
- **Vertical bar chart** showing p-value
- **Strictness threshold line**
- **Color zones:** Not surprising → Very surprising

### Mathematical Calculations

#### Proportion Z-Test
```
Sample proportion: p̂ = x/n
Standard error: SE = √[p₀(1−p₀)/n]
Test statistic: z = (p̂ − p₀) / SE
p-value = 2 × P(Z ≥ |z|) for two-tailed test
```

#### Decision Rule
```
If p-value < α: Reject H₀ (doubt the claim)
If p-value ≥ α: Fail to reject H₀ (insufficient evidence)
```

#### Error Types
- **Type I Error (False Alarm)** - Reject true H₀
- **Type II Error (Missed Mistake)** - Fail to reject false H₀

### Expected Outputs

#### Step 3 Output
- **User's intuitive prediction** before calculation
- **Comparison** to statistical result

#### Step 4 Output
- **p-value** with explanation
- **Decision:** Doubt or insufficient evidence
- **Verdict comparison:** User vs. statistical test
- **Outcome stamp:**
  - ✓ Correct / Correct Catch
  - ✗ False Alarm / Missed Mistake

#### Step 5 Output
- **100 study results** histogram
- **Counts:**
  - Studies that doubted claim
  - Studies that didn't doubt
- **Error rate analysis**
- **Comparison to theoretical α**

### Educational Value
- **Hands-on hypothesis testing** workflow
- **p-value interpretation** without formulas first
- **Type I/II error** concrete visualization
- **Sample size impact** on power
- **Significance level** trade-offs
- **Multiple testing** to understand long-run behavior

---

## ST-4: Bootstrap and Permutation Testing

### Location
- **Main File:** `components/simulations/st4/st4sim.tsx`
- **Supporting Files:**
  - `resampleMath.ts` (resampling algorithms)
  - `dataPlot.tsx` (original data visualization)
  - `distributionPlot.tsx` (resampling distribution)
  - `types.ts`

### Algorithm/Method

#### Two Complementary Techniques

**1. Bootstrap Method**
- Resamples **with replacement** from observed data
- Estimates **confidence intervals** for statistics
- Assesses **parameter uncertainty**

**2. Permutation Test**
- Shuffles **combined data** to simulate null hypothesis
- Tests whether observed difference is **due to chance**
- Calculates **p-value** from null distribution

### Key Inputs & Parameters

#### Dataset Presets
1. **Worked Example** (Syllabus)
   - Group A: [12, 15, 14, 10, 13]
   - Group B: [16, 18, 15, 17, 19]
   
2. **Clinical Recovery** (larger samples)
   
3. **Skewed Web Latency** (non-normal data)

#### Test Statistics
- **Difference in Means** - Most common
- **Difference in Medians** - Robust to outliers
- **20% Trimmed Means** - Remove extreme values

#### Resample Count
- **1,000** - Quick exploration
- **5,000** - More stable estimates
- **10,000** - Publication-quality precision

### Interactive Controls

#### Mode Switcher
- **Bootstrap Tab** - Confidence intervals
- **Permutation Test Tab** - Hypothesis testing

#### Sampling Actions
- **Step Single Resample** - See one iteration
- **Recalculate (1K, 5K, 10K)** - Batch processing
- **Animated progress** during computation

### Visualizations

#### Original Data Plot
- **Dot plots** for both groups
- **Group means** marked
- **Observed difference** highlighted

#### Bootstrap Distribution
- **Histogram** of resampled statistics
- **95% Confidence interval** shaded
- **Observed statistic** vertical line
- **Distribution shape** (often normal per CLT)

#### Permutation Null Distribution
- **Histogram** of shuffled statistics
- **Observed statistic** vertical line
- **Extreme values** in tails highlighted
- **p-value** calculation visual

### Mathematical Calculations

#### Bootstrap Confidence Interval
```
1. Resample with replacement B times
2. Calculate statistic for each resample
3. Sort B statistics
4. CI = [statistic(0.025×B), statistic(0.975×B)]
```

#### Permutation p-value
```
1. Pool all data: combined = [A, B]
2. Shuffle B times
3. Split back into groups of size |A|, |B|
4. Calculate statistic for each shuffle
5. p-value = (count(|shuffle_stat| ≥ |observed|) + 1) / (B + 1)
```

#### Trimmed Mean (20%)
```
1. Sort values
2. Remove 20% from each end
3. Average remaining 60%
4. Robust to outliers
```

### Expected Outputs

#### Bootstrap Results
- **Empirical 95% CI** bounds
- **Bootstrap standard error**
- **Distribution histogram** with overlay
- **Interpretation:** "We are 95% confident the true difference is between [L, U]"

#### Permutation Results
- **p-value** (two-tailed)
- **Count of extreme outcomes**
- **Total shuffles performed**
- **Null distribution visualization**
- **Interpretation:** "If groups were identical, we'd see this difference in X% of shuffles"

### Educational Value
- **Nonparametric methods** - No normality assumption needed
- **Computational inference** - Bootstrap when theory is hard
- **Exact tests** - Permutation gives exact p-values
- **Robustness** - Trimmed means handle outliers
- **Visual intuition** - See sampling/null distributions directly

---

## ST-5: Bayesian Inference with Beta Distributions

### Location
- **Main File:** `components/simulations/st5/st5sim.tsx`
- **Supporting Files:**
  - `betaMath.ts` (Beta distribution calculations)
  - `canvasVisualizer.tsx` (curve plotting)
  - `types.ts`

### Algorithm/Method
Bayesian coin-flip inference using conjugate Beta-Binomial model:

```
Prior: Beta(α, β)
Likelihood: Binomial(heads, tails)
Posterior: Beta(α + heads, β + tails)
```

### Key Inputs & Parameters

#### Prior Parameters
- **α (alpha)** - Prior heads pseudocount: Range 0.5 to 50, step 0.5
- **β (beta)** - Prior tails pseudocount: Range 0.5 to 50, step 0.5

#### Observed Data
- **Heads** - Number of heads observed: Range 0 to 100, step 1
- **Tails** - Number of tails observed: Range 0 to 100, step 1

#### Preset Priors
1. **Flat (1, 1)** - Uniform/non-informative
2. **Weak (2, 2)** - Slight regularization
3. **Strong (20, 20)** - Strong prior belief (fair coin)

### Interactive Controls
- **Four parameter sliders** with real-time updates
- **Preset buttons** for common scenarios
- **Increment heads/tails** buttons for sequential updates
- **Synchronous visualization** updates

### Visualizations

#### Three-Curve Overlay Plot
1. **Prior curve** (before seeing data)
   - Beta(α, β) PDF
   - Shows initial belief
   
2. **Likelihood curve** (normalized)
   - Proportional to Binomial likelihood
   - Shows data support
   - Scaled to fit same y-axis
   
3. **Posterior curve** (after updating)
   - Beta(α+heads, β+tails) PDF
   - Final belief after seeing data

#### Visual Elements
- **X-axis:** Coin bias probability p ∈ [0, 1]
- **Y-axis:** Density (auto-scaled)
- **Mean markers** on curves
- **95% Credible interval** shaded on posterior
- **Color coding** for prior/likelihood/posterior

### Mathematical Calculations

#### Beta Distribution PDF
```
Beta(p | α, β) = p^(α-1) × (1-p)^(β-1) / B(α, β)
where B(α, β) = Γ(α) × Γ(β) / Γ(α + β)
```

#### Posterior Statistics
```
Posterior mean = (α + heads) / (α + β + heads + tails)
Posterior mode = (α + heads - 1) / (α + β + heads + tails - 2)
95% credible interval via numerical integration
```

#### Prior vs Data Influence
```
Prior weight = (α + β) / (α + β + heads + tails)
Data weight = (heads + tails) / (α + β + heads + tails)
```

### Expected Outputs

#### Summary Statistics Display
- **Prior mean** - E[p | α, β]
- **Posterior mean** - E[p | α+h, β+t]
- **Posterior mode** - Most probable value
- **95% Credible Interval** - [lower, upper]
- **Prior weight percentage** - How much prior matters
- **Sample size** - Total observations (h + t)

#### Real-time Feedback
- **Shape changes** as parameters adjust
- **Interval width** narrows with more data
- **Prior influence** weakens with more observations
- **Mode shifts** toward data

### Educational Value
- **Bayesian updating** visual demonstration
- **Prior specification** impact
- **Conjugate families** computational convenience
- **Credible vs confidence intervals** interpretation
- **Sequential learning** - add one coin flip at a time
- **Prior-data trade-off** explicit visualization

---

## ST-6: Statistical Quality Control & Shewhart Charts

### Location
- **Main File:** `components/simulations/st6/st6sim.tsx`
- **Supporting Files:**
  - `sqcMath.ts` (SPC calculations)
  - `xbarPlot.tsx` (X̄ chart)
  - `rPlot.tsx` (R chart)
  - `types.ts`

### Algorithm/Method
Monitors manufacturing process using **Shewhart control charts**:

1. **X̄ Chart** - Detects shifts in process mean
2. **R Chart** - Detects changes in process variability
3. **3σ limits** - Control limits at ±3 standard errors
4. **Average Run Length (ARL)** - Performance metric

### Key Inputs & Parameters

#### Process Settings
- **μ₀** - Target mean: Adjustable baseline
- **σ** - Process standard deviation: Inherent variation
- **n** - Subgroup size: 2, 3, 4, 5, 6, 7, 8, 9
- **k** - Total subgroups: Number of time periods

#### Process Shift
- **δ (delta)** - Shift magnitude: 0σ, 0.5σ, 1.0σ, 1.5σ, 2.0σ
- **Shift start** - Which subgroup shift begins
- **Shift type** - Mean shift (location change)

#### Preset Scenarios
1. **Worked Example** (Montgomery textbook)
   - μ₀=50, σ=2, n=5, 1.0σ shift at subgroup 12
2. **In-Control Baseline** - No shift (δ=0)
3. **Subtle Shift** - 0.5σ change
4. **Large Shift** - 2.0σ change

### Interactive Controls
- **Preset selector** - Load common scenarios
- **Parameter fields** - Customize process
- **Regenerate button** - New random data
- **Hover tooltips** - Inspect subgroup details

### Visualizations

#### X̄ Control Chart
- **Line plot** connecting subgroup means
- **Center line (CL)** at μ₀
- **Upper control limit (UCL)** at μ₀ + 3σ/√n
- **Lower control limit (LCL)** at μ₀ - 3σ/√n
- **Out-of-control points** highlighted in red
- **Shift marker** vertical line

#### R Control Chart
- **Line plot** of subgroup ranges
- **Center line** at d₂σ (expected range)
- **Upper control limit** at D₄σ
- **Lower control limit** at D₃σ
- **Out-of-control ranges** highlighted

#### Metrics Dashboard
- **First signal subgroup** - When alarm triggered
- **Detection delay** - Subgroups from shift to signal
- **Total violations** - Points outside limits
- **Theoretical ARL₁** - Expected detection time

### Mathematical Calculations

#### X̄ Chart Control Limits
```
CL = μ₀
UCL = μ₀ + 3σ/√n
LCL = μ₀ - 3σ/√n
Standard error = σ/√n
```

#### R Chart Control Limits
```
Expected range: R̄ = d₂σ
UCL = D₄ × R̄
LCL = D₃ × R̄
(D₃, D₄, d₂ from SPC constants table)
```

#### Average Run Length
```
ARL₀ = 370 (in-control, false alarm rate ≈ 0.0027)
ARL₁(δ, n) = 1 / P(signal | shift of δσ, subgroup size n)

For 1σ shift with n=5:
ARL₁ ≈ 44 subgroups (theoretical)
```

### Expected Outputs

#### Chart Signals
- **Red points** when X̄ or R exceed limits
- **First detection time** displayed
- **Empirical delay** vs theoretical ARL₁
- **Multiple signals** if shift persists

#### Performance Analysis
- **Detection effectiveness** - Did it catch the shift?
- **False alarms** - Signals when in-control
- **Subgroup size impact** - Larger n → faster detection
- **Shift size impact** - Larger δ → easier to detect

### Educational Value
- **Process vs specification limits** distinction
- **Control chart interpretation** - signal rules
- **Subgroup size selection** trade-offs
- **Average Run Length** as performance metric
- **Type I/II errors** in SPC context
- **R chart complements X̄ chart** - catch variance changes
- **Real-world applications** - manufacturing quality

---

## ST-7: Design of Experiments

### Location
- **Main File:** `components/simulations/st7/st7sim.tsx`
- **Supporting Files:**
  - `design.ts` (factorial design generation)
  - Various plot components

### Algorithm/Method
Full factorial experimental design with:

1. **2ᵏ factorial structure** (k = 2, 3, or 4 factors)
2. **Replication** for error estimation
3. **Main effects** analysis
4. **Interaction effects** analysis
5. **ANOVA** decomposition

### Key Inputs & Parameters

#### Design Structure
- **Factor count** - 2, 3, or 4 factors
- **Factor names** - A, B, C, D
- **Low/high levels** - Real-world values for each factor

#### Response Generation
- **Intercept** - Baseline response
- **Main effects** - Effect of each factor (A, B, C, D)
- **Two-way interactions** - AB, AC, AD, BC, BD, CD
- **Three-way interactions** - ABC, ABD, ACD, BCD (if k≥3)
- **Four-way interaction** - ABCD (if k=4)
- **Noise SD** - Random error term
- **Random seed** - Reproducibility

#### Experimental Parameters
- **Replicates** - 1 to 10 runs per treatment
- **Total runs** - 2ᵏ × replicates

### Interactive Controls

#### Factor Setup
- **Factor count selector** - 2, 3, or 4
- **Low/high value fields** - Customize levels
- **Factor name display** - Labels for interpretation

#### Effect Editor
- **Effect magnitude sliders** - Set true effects
- **Expandable term list** - Show/hide higher-order interactions
- **Preset defaults** - A=8, B=-4, AB=6

#### Regeneration
- **Seed field** - Control randomness
- **Regenerate button** - New observations with same design

### Visualizations

#### Main Effects Plot
- **Line segment per factor**
- **X-axis:** Factor identity (A, B, C, D)
- **Y-axis:** Mean response
- **Endpoints:** Response at low vs high level
- **Slope indicates effect magnitude**
- **Parallel lines** → no interaction

#### Interaction Plots
- **Selected pair of factors** (e.g., A×B)
- **X-axis:** Levels of factor A (low, high)
- **Two lines:** One for each level of factor B
- **Non-parallel lines** → interaction present
- **Crossing lines** → strong interaction

#### ANOVA Table
- **Source** | **DF** | **Sum Sq** | **Mean Sq** | **F** | **p-value**
- Main effects (A, B, C, D)
- Two-way interactions
- Three/four-way interactions
- Residual error
- Total

### Mathematical Calculations

#### Effect Estimation
```
Main effect of A = ȳ(A+) - ȳ(A-)
where ȳ(A+) = mean when A at high level
      ȳ(A-) = mean when A at low level
```

#### Interaction Effect
```
AB interaction = [ȳ(A+,B+) - ȳ(A+,B-)] - [ȳ(A-,B+) - ȳ(A-,B-)]
Measures how A's effect changes at different B levels
```

#### ANOVA F-test
```
F = MS(effect) / MS(error)
p-value from F-distribution(df_effect, df_error)
Reject if p < 0.05 → effect is significant
```

#### Replication Impact
```
SE(effect) = σ√(4/(2ᵏr))
where r = replicates
More replicates → smaller SE → better power
```

### Expected Outputs

#### Main Effects Summary
- **Bar chart** showing relative effect sizes
- **Rank ordering** of factor importance
- **Sign indication** (increase vs decrease)

#### Interaction Insights
- **Which factor pairs interact?**
- **Magnitude of interaction** vs main effects
- **Practical interpretation** - optimal factor combinations

#### ANOVA Results
- **Significant effects** (p < 0.05 highlighted)
- **Effect hierarchy** - main > two-way > three-way
- **Residual diagnostics** - check model assumptions
- **R² value** - variance explained

### Educational Value
- **Factorial efficiency** - vary factors simultaneously
- **Interaction discovery** - one-at-a-time misses this
- **ANOVA interpretation** - decompose variance sources
- **Design principles** - replication, randomization, blocking
- **Higher-order effects** usually negligible (effect hierarchy)
- **Practical optimization** - find best factor settings

---

## ST-8: Time Series Analysis and ARIMA

### Location
- **Main File:** `components/simulations/st8/st8sim.tsx`
- **Supporting Files:**
  - `series.ts` (data generation, decomposition)
  - `arima.ts` (ARIMA fitting)
  - `diagnostics.ts` (ADF test, ACF/PACF)
  - Multiple chart components

### Algorithm/Method
Comprehensive time series workflow:

1. **Series Decomposition** - Trend, seasonal, residual
2. **Stationarity Testing** - Augmented Dickey-Fuller test
3. **Model Identification** - ACF/PACF analysis
4. **ARIMA Fitting** - Estimate (p,d,q) model
5. **Forecasting** - Predict future values with intervals

### Key Inputs & Parameters

#### Series Generation
- **Preset** - Combined, Trend-only, Seasonal-only, Random walk
- **Length** - Number of observations
- **Seed** - Reproducible generation
- **Components:**
  - Intercept (baseline level)
  - Trend (linear slope)
  - Amplitude (seasonal strength)
  - Period (seasonal cycle length)
  - Noise SD (random variation)
  - φ (AR coefficient)

#### Decomposition
- **Seasonal period** - 12 (monthly), custom
- **Mode** - Additive vs Multiplicative
- **Seasonally adjust?** - Remove seasonal component

#### Stationarity Testing
- **Target series** - Original, Adjusted, Differenced
- **Lag count** - For ADF test regression
- **Deterministic terms** - Constant, Trend, None

#### ARIMA Specification
- **p** - AR order (0-5)
- **d** - Differencing order (0-2)
- **q** - MA order (0-5)
- **Include constant?** - Intercept in ARIMA

#### Forecasting
- **Horizon** - Steps ahead (1-36)
- **Interval** - 80% or 95% prediction interval

### Interactive Controls

#### Tabs
- **Analysis Tab** - Decomposition, diagnostics
- **Forecast Tab** - ARIMA fitting, predictions

#### Series Input
- **Generate** - Create synthetic series
- **Upload CSV** - Load real data
- **Preset selector** - Quick scenarios

#### ACF/PACF
- **Max lag** - How many lags to display (1-30)
- **Significance bands** - ±1.96/√n lines

### Visualizations

#### Time Series Line Chart
- **X-axis:** Time index or labels
- **Y-axis:** Value
- **Multiple series overlay** - Original, trend, seasonal
- **Forecast extension** - Future predictions

#### Decomposition Charts (4 panels)
1. **Observed** - Original series
2. **Trend** - Smoothed long-term movement
3. **Seasonal** - Repeating pattern
4. **Residual** - Unexplained variation

#### ACF Correlogram
- **Vertical bars** per lag
- **Height = autocorrelation** value
- **Confidence bands** (blue shaded region)
- **Significant lags** highlighted

#### PACF Correlogram
- **Similar to ACF** but partial correlations
- **Used for AR order selection**
- **Cut-off pattern** indicates pure AR

#### Forecast Chart
- **Historical data** (solid line)
- **Point forecasts** (dashed line)
- **Prediction interval** (shaded cone)
- **Forecast cut line** separating past/future

### Mathematical Calculations

#### Classical Decomposition
```
Additive: Y_t = T_t + S_t + R_t
Multiplicative: Y_t = T_t × S_t × R_t

Trend: Moving average smoothing
Seasonal: Average by period after detrending
Residual: Y - Trend - Seasonal
```

#### Augmented Dickey-Fuller Test
```
Δy_t = α + βt + γy_{t-1} + Σφ_jΔy_{t-j} + ε_t
H₀: γ = 0 (unit root → non-stationary)
H₁: γ < 0 (stationary)
Test statistic compared to Dickey-Fuller critical values
```

#### ACF & PACF
```
ACF(k) = Cov(Y_t, Y_{t-k}) / Var(Y_t)
PACF(k) = correlation controlling for Y_{t-1}, ..., Y_{t-k+1}

Confidence band: ±1.96/√n
Significant if |ACF| or |PACF| exceeds band
```

#### ARIMA Model
```
(1 - φ₁L - ... - φₚLᵖ)(1-L)ᵈY_t = c + (1 + θ₁L + ... + θ_qLᵍ)ε_t

p = AR order (memory from past values)
d = Differencing (achieve stationarity)
q = MA order (memory from past errors)
```

#### Forecasting
```
Ŷ_{T+h} = E[Y_{T+h} | Y_T, Y_{T-1}, ...]
SE(h) increases with horizon h
95% interval: Ŷ ± 1.96 × SE(h)
```

### Expected Outputs

#### Decomposition Results
- **Four component series** extracted
- **Seasonally adjusted series** if requested
- **Variance proportions** - % from trend/seasonal/noise

#### ADF Test Results
- **Test statistic** value
- **p-value** (reject if < 0.05 → stationary)
- **Conclusion** - "Series is stationary" or "Cannot reject unit root"

#### Model Diagnostics
- **Fitted ARIMA** coefficients
- **Standard errors** of estimates
- **AIC/BIC** information criteria
- **Residual ACF** (should look like white noise)

#### Forecast Output
- **h-step ahead predictions** (table and chart)
- **Prediction intervals** (lower, point, upper)
- **Interval widening** with horizon
- **Back-transformed** to original scale if differenced

### Educational Value
- **Decomposition** reveals time series structure
- **Stationarity** as prerequisite for ARIMA
- **ACF/PACF** pattern recognition for model selection
- **Differencing** to handle trends
- **Forecast uncertainty** quantification
- **Model comparison** via AIC/BIC
- **Real-world application** - economic, weather, demand forecasting

---

## AI EXPERIMENTS

## AI-2: Constraint Satisfaction Problems

### Location
- **Main File:** `components/simulations/ai/stage5/experiments/Csp.tsx`
- **Supporting Files:**
  - `core/csp.ts` (CSP solver algorithms)
  - `core/puzzles.ts` (Sudoku, scheduling problems)

### Algorithm/Method
Implements multiple CSP solving strategies:

1. **Backtracking Search** - Depth-first with backtracking
2. **Forward Checking (FC)** - Prune ahead when assigning
3. **Maintaining Arc Consistency (MAC)** - Run AC-3 during search
4. **Standalone AC-3** - Propagation without search

**Variable Ordering Heuristics:**
- **MRV (Minimum Remaining Values)** - Pick most constrained variable
- **Degree Heuristic** - Tie-breaker using constraint count
- **Input Order** - Sequential selection

### Key Inputs & Parameters

#### Problem Selection

**Sudoku Puzzles:**
- **Easy Preset** - Minimal clues, straightforward
- **Hard Preset** - Fewer clues, requires search
- **Custom Grid** - 9×9 text input (0 or . for blanks)

**Exam Scheduling:**
- **Exam list** - Format: "Exam:slot1,slot2,..."
- **Conflicts** - Pairs that can't overlap: "ExamA,ExamB"
- **Preset Timetable** - Pre-loaded scenario

#### Solver Configuration
- **Solver dropdown** - Backtracking / Forward Checking / MAC
- **MRV checkbox** - Enable minimum remaining values
- **Degree checkbox** - Use degree heuristic (requires MRV)

#### Playback Controls
- **Speed** - Slow (340ms), Normal (100ms), Fast (45ms), Maximum (16ms)
- **Batch size** - 1 (Slow) to 2,500 steps (Maximum)

### Interactive Controls

#### Execution
- **Run button** - Start/pause search
- **Step button** - Single operation (paused only)
- **Reset button** - Clear and restart
- **Cancel button** - Stop mid-search
- **Propagate only (AC-3)** - Constraint propagation without search

#### Comparison
- **Compare all solvers** - Automated benchmark
  - Runs all 3 solvers on same puzzle
  - Records assignments, backtracks, pruned values
  - Populates observations table

### Visualizations

#### Sudoku Board
- **9×9 grid** with 3×3 boxes
- **Cell states:**
  - Bold numbers = Clues (given)
  - Regular numbers = Assigned by solver
  - Small candidates = Domain values (1-9)
  - Empty = Unassigned, no candidates left
- **Color coding:**
  - Green = Recently pruned
  - Orange = Recently restored (backtracked)
  - Red = Conflict detected
  - Blue = Active cell or neighbors
- **Box borders** thick lines every 3 cells

#### Exam Schedule Grid
- **Rows = Exams**, **Columns = Timeslots**
- **Cell content:**
  - "Assigned" = Exam scheduled here
  - "Available" = Valid slot in domain
  - "—" = Not in domain or already assigned elsewhere
- **Conflict highlighting** when violated

#### Conflict List
- **Collapsible details** showing all binary constraints
- **Example:** "Math 101 and Physics 101" can't share slot

### Mathematical Calculations

#### Domain Reduction
```
Forward Checking:
  When X=v assigned:
    For each neighbor Y of X:
      Remove v from Domain(Y)
      If Domain(Y) becomes empty → backtrack
```

#### Arc Consistency (AC-3)
```
Queue ← all arcs (X,Y)
While Queue not empty:
  Remove arc (X,Y) from Queue
  If Revise(X,Y):  # removed some values from Domain(X)
    If Domain(X) empty → return failure
    For each neighbor Z of X (except Y):
      Add (Z,X) to Queue
```

#### MRV Heuristic
```
Select variable X with minimum |Domain(X)|
Tie-break using Degree (most constraints)
Rationale: Fail fast if unsat, reduce branching if sat
```

### Expected Outputs

#### Real-time Metrics
- **Assignments** - Variable←value operations
- **Backtracks** - Retractions due to failure
- **Values pruned** - Domain reductions
- **Status** - Ready / Running / Solved / Unsatisfiable / Cancelled

#### Operation Messages
- "Assigning cell r3c5 to 7"
- "Pruning 7 from neighbors of r3c5"
- "Domain empty for r2c8, backtracking"
- "Arc consistency established, 143 values pruned"
- "Solution found in 42 assignments"

#### Comparison Table
| Puzzle | Solver | Ordering | Assignments | Backtracks | Pruned | Outcome |
|--------|--------|----------|-------------|------------|--------|---------|
| Easy Sudoku | Backtracking | MRV+degree | 36 | 0 | 0 | Solved |
| Easy Sudoku | FC | MRV+degree | 36 | 0 | 189 | Solved |
| Easy Sudoku | MAC | MRV+degree | 36 | 0 | 243 | Solved |

### Educational Value
- **Search space visualization** - See backtracking in action
- **Heuristic impact** - MRV dramatically reduces search
- **Propagation power** - MAC catches conflicts early
- **CSP components** - Variables, domains, constraints
- **Algorithm comparison** - Backtracking < FC < MAC efficiency
- **Real problems** - Sudoku, scheduling, map coloring
- **Complexity** - Exponential worst-case, good heuristics essential

---

## AI-3: Fuzzy Logic Simulator

### Location
- **Main File:** `components/simulations/ai/stage5/experiments/Fuzzy.tsx`
- **Supporting Files:**
  - `core/fuzzy.ts` (Mamdani inference engine)

### Algorithm/Method
**Mamdani Fuzzy Inference System** for fan controller:

1. **Fuzzification** - Map crisp temperature to membership degrees
2. **Rule Evaluation** - Compute rule strengths (AND/OR/NOT)
3. **Implication** - Clip consequent fuzzy sets
4. **Aggregation** - Combine clipped sets
5. **Defuzzification** - Centroid method to get crisp fan speed

### Key Inputs & Parameters

#### Input Variable (Temperature)
- **Range:** 0°C to 40°C
- **Current value:** Slider or numeric input
- **Membership functions:** Cold, Warm, Hot

#### Output Variable (Fan Speed)
- **Range:** 0% to 100%
- **Membership functions:** Low, Medium, High

#### Membership Function Shape
- **Triangle** - 3 breakpoints (a, b, c)
  - Linear rise from a to b
  - Linear fall from b to c
- **Trapezoid** - 4 breakpoints (a, b, c, d)
  - Rise from a to b
  - Flat top from b to c
  - Fall from c to d

#### Breakpoints (editable)
- **Temperature:**
  - Cold: Default triangle at [0, 10, 20]
  - Warm: Default triangle at [15, 25, 35]
  - Hot: Default triangle at [30, 40, 40]
- **Fan Speed:**
  - Low: Default triangle at [0, 20, 40]
  - Medium: Default triangle at [30, 50, 70]
  - High: Default triangle at [60, 80, 100]

#### Fuzzy Rules (editable)
Example default rules:
1. IF Cold THEN Low
2. IF Warm THEN Medium
3. IF Hot THEN High
4. IF Cold AND NOT Hot THEN Low (compound rule)

**Rule structure:**
- **Antecedent:** 1 or 2 temperature terms
- **Join operator:** AND / OR (if 2 terms)
- **Negation:** NOT checkbox per term
- **Consequent:** One fan speed term

### Interactive Controls

#### Temperature Input
- **Range slider** - 0 to 40, step 0.5
- **Numeric field** - Precise entry
- **Real-time update** - Instant recalculation

#### Membership Function Editor (Collapsible)
- **Shape selector** - Triangle vs Trapezoid
- **Breakpoint fields** - Numeric inputs for a, b, c, d
- **Drag handles** on plot - Direct visual editing
- **Validation** - Ensures a ≤ b ≤ c ≤ d

#### Rule Editor
- **Add rule** - Create new rule (up to reasonable limit)
- **Remove rule** - Delete button per rule
- **Term dropdowns** - Select temperature/fan terms
- **Join selector** - Single / AND / OR
- **NOT checkboxes** - Negate terms

#### Preset Button
- **Reset defaults** - Restore original configuration

### Visualizations

#### Temperature Membership Plot
- **X-axis:** Temperature 0-40°C
- **Y-axis:** Membership degree 0-1
- **Three overlapping curves** (Cold, Warm, Hot)
- **Vertical marker** at current temperature
- **Filled circles** at membership values
- **Color coding:** Blue, Orange, Green
- **Legend** showing current degrees:
  - Cold: 0.750
  - Warm: 0.250
  - Hot: 0.000

#### Fan Speed Output Plot
- **X-axis:** Fan speed 0-100%
- **Y-axis:** Membership degree 0-1
- **Gray outlines** - Original membership functions
- **Dashed colored lines** - Clipped consequents (height = rule strength)
- **Filled teal curve** - Aggregated output membership
- **Vertical marker** at centroid (defuzzified output)
- **Legend:**
  - Clipped Low / Medium / High
  - Aggregate membership
  - Centroid position

### Mathematical Calculations

#### Fuzzification
```
For temperature T = 15°C and membership function "Cold" = Triangle(0,10,20):
  If T ≤ 10: μ = (T-0)/(10-0) = 15/10 = 1.0 (capped)
  If T > 10: μ = (20-T)/(20-10) = (20-15)/10 = 0.5
Result: μ_Cold(15) = 0.5
```

#### Rule Strength (AND = min, OR = max)
```
Rule: IF Cold AND Warm THEN Medium
  Strength = min(μ_Cold, μ_Warm) = min(0.5, 0.25) = 0.25

Rule: IF Cold OR Hot THEN Low
  Strength = max(μ_Cold, μ_Hot) = max(0.5, 0.0) = 0.5

Rule: IF NOT Warm THEN High
  Strength = 1 - μ_Warm = 1 - 0.25 = 0.75
```

#### Implication (Clipping)
```
Clip output fuzzy set at rule strength α:
  μ_clipped(y) = min(α, μ_original(y))
Example: If rule strength = 0.4 and Medium(50%) = 0.8
  Clipped membership = min(0.4, 0.8) = 0.4
```

#### Aggregation (Union = max)
```
μ_aggregate(y) = max over all rules (μ_clipped_rule(y))
Combines all clipped consequents into single fuzzy output
```

#### Defuzzification (Centroid)
```
Centroid = ∫ y × μ_aggregate(y) dy / ∫ μ_aggregate(y) dy
Numerical approximation over discrete samples
Result: Crisp fan speed value

If no area (all rules strength = 0): Output = Undefined
```

### Expected Outputs

#### Main Result Display
- **Fan Speed:** 42.37% (or "Undefined")
- **Rule strengths:** Shown per rule
  - Rule 1: 0.750
  - Rule 2: 0.250
  - Rule 3: 0.000
  - Rule 4: 0.750

#### Validation Messages
- **Error:** "Membership function Cold has breakpoints out of order"
- **Warning:** "No rule contributes output area. The centroid is undefined."
- **Info:** Updates when configuration changes

#### Observations Table
| Temperature | Cold | Warm | Hot | Fan Speed | Configuration |
|-------------|------|------|-----|-----------|---------------|
| 15°C | 0.500 | 0.250 | 0.000 | 42.37% | [view settings] |
| 25°C | 0.000 | 1.000 | 0.167 | 50.00% | [view settings] |

### Educational Value
- **Fuzzy logic principles** - Handle imprecise concepts
- **Membership functions** - Flexible input/output representation
- **Rule-based reasoning** - Human-interpretable knowledge
- **Linguistic variables** - "Cold", "Warm" instead of exact thresholds
- **Mamdani inference** - Most common fuzzy controller type
- **Defuzzification** - Convert fuzzy output to control signal
- **Real-world application** - Temperature control, washing machines, cameras
- **Nonlinearity** - Complex input-output mapping without equations

---

## AI-4: Genetic Algorithm and TSP

### Location
- **Main File:** `components/simulations/ai/stage5/experiments/Genetic.tsx`
- **Supporting Files:**
  - `core/tsp.ts` (GA engine and TSP operations)

### Algorithm/Method
**Genetic Algorithm** to solve **Traveling Salesman Problem:**

1. **Initialization** - Random population of tour permutations
2. **Evaluation** - Calculate Euclidean tour length (fitness)
3. **Selection** - Choose parents (Roulette or Tournament)
4. **Crossover** - Order crossover (OX) to combine parent tours
5. **Mutation** - Swap mutation to explore new solutions
6. **Elitism** - Preserve best individuals
7. **Replacement** - Form next generation
8. **Repeat** until generation limit reached

### Key Inputs & Parameters

#### City Generation
- **City count:** 4 to 240 cities
- **City seed:** 0 to 4,294,967,295 (reproducible layouts)
- **Coordinates:** Random uniform [0,100] × [0,100]

#### Genetic Algorithm Settings
- **Population size:** 10 to 240 individuals
- **Generations:** 10 to 500 iterations
- **Crossover probability:** 0.0 to 1.0 (typically 0.8-0.95)
- **Mutation probability:** 0.0 to 1.0 (typically 0.01-0.1)
- **Selection method:**
  - Tournament (size 2 to population size)
  - Roulette wheel
- **Elite count:** 0 to population-1 (typically 1-5)
- **Evolution seed:** Reproducible random numbers

### Interactive Controls

#### City Management
- **Generate cities** - Create new problem instance
- **City count field** - Adjust problem size
- **City seed field** - Change random layout

#### Evolution Control
- **Run/Pause** - Start/stop evolution
- **Next generation** - Single step (manual)
- **Reset** - Restart generation 0
- **Cancel** - Stop evolution early

#### Parameter Adjustment
- **Number fields** for all GA parameters
- **Dropdown** for selection method
- **Real-time validation** - Prevents invalid configs

#### Comparison Tools
- **Save baseline** - Store current settings
- **Comparison seeds** - Comma-separated list (e.g., "42,43,44")
- **Compare settings** - Run baseline vs contender multiple times
- **Record observation** - Save result to table

### Visualizations

#### City Map
- **2D scatter plot** of city coordinates
- **Axes:** 0-100 (x and y)
- **City dots:** 
  - Start city: Larger circle (6px radius)
  - Other cities: Regular circles (4.4px)
- **City labels:** ID numbers (shown if ≤30 cities)
- **Tour polyline:** Connects cities in best order (closed loop)
- **Color:** Blue tour line, green start city

#### Fitness History Chart
- **X-axis:** Generation number (0 to max)
- **Y-axis:** Tour length (fitness, inverted = shorter is better)
- **Two lines:**
  - Solid blue: Best fitness in population
  - Dashed orange: Population average fitness
- **End markers:** Circles at final generation
- **Trend:** Shows convergence over time

#### Comparison Table
| Evolution Seed | Baseline Best Length | Contender Best Length |
|----------------|----------------------|----------------------|
| 42 | 456.123 | 442.789 |
| 43 | 471.234 | 468.901 |
| Mean | 463.679 | 455.845 |

### Mathematical Calculations

#### Tour Length (Euclidean)
```
Length = Σ(i=0 to n-1) distance(city[tour[i]], city[tour[i+1]])
         + distance(city[tour[n-1]], city[tour[0]])  // close loop

distance(A, B) = √[(A.x - B.x)² + (A.y - B.y)²]
```

#### Roulette Selection
```
Fitness_scaled(i) = 1 / (1 + Length(i))  // shorter = better
Probability(i) = Fitness_scaled(i) / Σ(Fitness_scaled)
Cumulative probabilities → spin wheel → select parent
```

#### Tournament Selection
```
Randomly pick k individuals
Select fittest among them as parent
Larger k → more selection pressure
```

#### Order Crossover (OX)
```
1. Select random substring from Parent1
2. Copy substring to Offspring at same positions
3. Fill remaining positions with Parent2 cities (in order, skip duplicates)
Example:
  Parent1: [1,2,3,4,5,6,7,8]
  Parent2: [3,7,5,1,6,8,2,4]
  Substring [3,4]: Copy indices 2-3 from Parent1
  Offspring: [7,5,3,4,6,8,2,1] (filled from Parent2 order)
```

#### Swap Mutation
```
Randomly pick two positions i, j
Swap tour[i] ↔ tour[j]
Applied with probability p_mutation per offspring
```

#### Elitism
```
Sort population by fitness
Copy top e individuals to next generation unchanged
Preserves best solutions found so far
```

### Expected Outputs

#### Real-time Metrics
- **Generation:** Current iteration (0 to max)
- **Best length:** Shortest tour in population (3 decimals)
- **Improvement:** % reduction from gen 0 to current
- **Status:** Ready / Running / Paused / Complete / Invalid / Cancelled

#### Final Results
- **Best tour found** - Visualized on map
- **Final fitness** - Numerical tour length
- **Generation reached** - If stopped early
- **Population convergence** - Visible in fitness chart

#### Observations Table
| Cities/Seed | Evolution Seed | Generation | Best Length | Improvement | Settings |
|-------------|----------------|------------|-------------|-------------|----------|
| 20/42 | 101 | 300 | 243.567 | 18.42% | Tournament(5)·Pop.80·300gen·pC0.9·pM0.05·2elites |

#### Comparison Summary
- **Paired seed results** - Same city layout, different evolution
- **Mean comparison** - Average performance across seeds
- **Setting descriptions** - Readable configuration summary

### Educational Value
- **Evolutionary computation** - Natural selection metaphor
- **Population-based search** - Explore multiple solutions simultaneously
- **Genetic operators** - Crossover (exploitation) vs Mutation (exploration)
- **Selection pressure** - Tournament size / roulette impact
- **Parameter tuning** - Critical for GA performance
- **Stochastic optimization** - Random seeds give different results
- **Combinatorial optimization** - TSP is NP-hard, GA finds good approximations
- **Convergence behavior** - Premature vs proper convergence

---

## AI-7: Pose Estimation with PoseNet

### Location
- **Main File:** `components/simulations/ai/stage5/experiments/Pose.tsx`
- **Supporting Files:**
  - `core/pose/decode.ts` (heatmap decoding)
  - `core/pose/geometry.ts` (coordinate transforms)
  - `core/pose/contract.json` (model specifications)
  - `usePoseCapture.ts` (camera/photo handling)

### Algorithm/Method
**PoseNet Neural Network** for single-person pose estimation:

1. **Input:** Image or webcam frame
2. **Processing:** Resize and normalize to model input size
3. **Inference:** Run TensorFlow.js PoseNet model
4. **Output:** 17 keypoint heatmaps + offset vectors
5. **Decoding:** 
   - Find peak in each heatmap (argmax)
   - Apply offset vectors for sub-pixel accuracy
   - Transform from model space to image space
6. **Filtering:** Confidence thresholding
7. **Skeleton:** Connect keypoints based on anatomical structure

### Key Inputs & Parameters

#### Image Input
- **Upload photo** - JPEG/PNG/WebP/BMP/AVIF/GIF
- **NASA sample** - Pre-loaded test image (spacewalk astronaut)
- **Start webcam** - Real-time camera capture
- **Stop webcam** - Disable camera

#### Model Configuration
- **Backend preference:**
  - Auto: Prefer WebGL, fallback to CPU
  - CPU only: Force CPU backend
- **Model phases:**
  - Idle: No input yet
  - Loading: Fetching model weights
  - Warming: First inference (slow)
  - Ready: Subsequent inferences (fast)
  - Error: Model failed to load

#### Confidence Threshold
- **Range:** 0.00 to 1.00, step 0.01
- **Default:** 0.50 (from contract.json)
- **Purpose:** Filter low-confidence keypoints
- **Impact:** Higher threshold → fewer visible joints

#### Display Options
- **Show keypoint labels** - Checkbox
- **Mirror camera preview** - Checkbox (webcam only)

### Interactive Controls

#### Actions
- **Reset** - Clear input, reload defaults
- **Run photo again** - Re-infer on same photo (after error)
- **Change threshold slider** - Real-time skeleton update
- **Joint selector** - Pick keypoint for heatmap display
- **Record observation** - Save to table

### Visualizations

#### Pose Overlay (Skeleton)
- **Canvas/SVG skeleton** overlaid on image
- **17 keypoints:**
  0. Nose
  1. Left Eye
  2. Right Eye
  3. Left Ear
  4. Right Ear
  5. Left Shoulder
  6. Right Shoulder
  7. Left Elbow
  8. Right Elbow
  9. Left Wrist
  10. Right Wrist
  11. Left Hip
  12. Right Hip
  13. Left Knee
  14. Right Knee
  15. Left Ankle
  16. Right Ankle

- **Connections (bones):**
  - Nose to eyes
  - Eyes to ears
  - Shoulders to hips (torso)
  - Shoulders to elbows to wrists (arms)
  - Hips to knees to ankles (legs)

- **Visual encoding:**
  - Dots: Keypoints (confidence > threshold)
  - Lines: Connections between visible keypoints
  - Selected joint: Larger radius (1.35×)
  - Labels: Optional text near joints

#### Joint Heatmap Visualization
- **Grid:** Model's internal resolution (e.g., 23×17)
- **Color scale:** Blue (low) → Yellow (high confidence)
- **Peak marker:** White square at argmax location
- **Selected joint name** in title
- **Gradient legend:** 0 to 1 confidence mapping

### Mathematical Calculations

#### Keypoint Decoding
```
1. Find peak in heatmap: (row*, col*) = argmax(heatmap_j)
2. Confidence score = heatmap_j[row*, col*]
3. Read offset vectors: dx = offset_x[row*, col*, j]
                         dy = offset_y[row*, col*, j]
4. Model coordinates: 
   x_model = col* * stride + dx
   y_model = row* * stride + dy
   where stride = inputSize / outputStride
5. Transform to source image:
   x_source = x_model * (imageWidth / modelWidth)
   y_source = y_model * (imageHeight / modelHeight)
```

#### Confidence Filtering
```
For each keypoint j:
  If score_j < threshold:
    Hide keypoint j
  If keypoint j or neighboring keypoint hidden:
    Hide connection (bone)
```

#### Mirroring (Camera)
```
If mirror enabled:
  x_display = imageWidth - x_source
  Also swap left/right keypoint labels semantically
```

### Expected Outputs

#### Keypoint Data (per joint)
- **Joint name** - e.g., "Left Elbow"
- **Peak confidence** - 0.9342 (4 decimals)
- **Peak row, column** - Heatmap indices: 8, 12
- **Offsets dx, dy** - Sub-pixel corrections: 2.34, -1.78
- **Model x, y** - Coordinates in model space: 134.56, 89.12
- **Source x, y** - Coordinates in original image: 456.78, 302.45

#### Skeleton Quality Metrics
- **Visible keypoint count** - How many pass threshold
- **Mean confidence** - Average score of visible joints
- **Inference time** - Milliseconds per frame
  - Cold start: 500-2000ms (first run)
  - Warm: 30-100ms (subsequent)

#### Status Indicators
- **Model state:** Loading / Warming / Ready / Error
- **Backend:** WebGL / CPU / —
- **Fallback message:** If WebGL unavailable
- **Input state:** Camera requesting / Photo loading / Ready

#### Observations Table
| Frame | Threshold | Count | Mean Conf. | Joint | Score | Angles | ms | Cold? |
|-------|-----------|-------|------------|-------|-------|--------|----|-------|
| photo1 | 0.50 | 15 | 0.782 | Nose | 0.954 | (angles) | 87 | No |
| webcam | 0.70 | 12 | 0.834 | L.Shoulder | 0.891 | (angles) | 42 | No |

### Educational Value
- **Deep learning inference** - In-browser neural network
- **Heatmap representation** - Spatial probability distributions
- **Confidence scores** - Uncertainty quantification
- **Offset regression** - Sub-pixel localization
- **Real-time processing** - WebGL acceleration
- **Computer vision pipeline** - Input → Model → Decode → Display
- **Human pose anatomy** - 17-keypoint skeleton structure
- **Practical AI** - Applications in fitness, sports, AR, gaming
- **Model limitations** - Single person, partial occlusion challenges

---

## SUMMARY STATISTICS

### Statistics Experiments Coverage
- **Total ST Experiments:** 8 (ST-1 through ST-8)
- **Implementation Status:** 100% complete
- **Core Topics:**
  - Probability distributions (ST-1)
  - Sampling theory (ST-2)
  - Inference (ST-3, ST-4, ST-5)
  - Quality control (ST-6)
  - Experimental design (ST-7)
  - Time series (ST-8)

### AI Experiments Coverage
- **Total AI Experiments:** 4 (AI-2, AI-3, AI-4, AI-7)
- **Implementation Status:** 100% complete per registry
- **Core Topics:**
  - Search (AI-2: CSP)
  - Reasoning (AI-3: Fuzzy Logic)
  - Optimization (AI-4: Genetic Algorithms)
  - Perception (AI-7: Pose Estimation)

### Common Implementation Patterns

#### User Interaction
- Real-time parameter adjustment with sliders
- Preset scenarios for guided learning
- Step-by-step execution with pause/resume
- Batch operations for efficiency
- Observations table for data collection

#### Visualization
- Interactive charts using Canvas/SVG
- Color-coded elements for clarity
- Hover tooltips for detailed inspection
- Responsive layouts (grid-based)
- Accessibility features (ARIA labels, keyboard navigation)

#### Educational Design
- Theory sections with mathematical foundations
- Worked examples from syllabus
- Common mistakes callouts
- Pro tips for deeper understanding
- Multiple difficulty levels (presets)

---

## TECHNICAL NOTES FOR FLUTTER IMPLEMENTATION

### Language Considerations
- **TypeScript → Dart** conversion required
- **React hooks → Flutter state management** (setState, Provider, Riverpod)
- **Canvas/SVG → CustomPainter** for visualizations

### Key Libraries Needed

#### Statistics (ST-1 to ST-8)
- `dart:math` - Basic mathematical functions
- Custom implementations for:
  - Probability distributions (Normal, Binomial, Poisson, Exponential)
  - Statistical tests (z-test, t-test, ADF)
  - ARIMA fitting (or use `time_series` package)
  - ACF/PACF calculations
  - Beta distribution functions

#### AI Experiments
- **AI-2 (CSP):** Custom constraint solver
- **AI-3 (Fuzzy):** Mamdani inference engine
- **AI-4 (GA):** Genetic algorithm implementation
- **AI-7 (PoseNet):** 
  - `tflite_flutter` for model inference
  - `camera` plugin for webcam
  - Pre-trained PoseNet model weights

### Performance Considerations
- **Heavy computations** (ARIMA, permutation tests, GA) → use Isolates
- **Real-time updates** (ST-2 streaming) → throttle setState calls
- **Large charts** (thousands of data points) → canvas optimization
- **Memory** - Clear observations tables when large

### UI Framework
- **Material Design** widgets for controls
- **CustomPaint** for statistical plots
- **AnimatedBuilder** for smooth transitions
- **ResponsiveLayout** for mobile/tablet/desktop

### Data Structures
- Use `List<double>` for time series
- Use `Map<String, dynamic>` for observations
- Use classes for complex types (Distribution, Rule, Keypoint)

---

## CONCLUSION

This inventory provides a complete technical specification of all 12 AI and Statistics experiments (ST-1 to ST-8, AI-2, AI-3, AI-4, AI-7) from the AI-DL Virtual Lab website. Each experiment has been analyzed for:

✓ Core algorithms and mathematical foundations  
✓ User inputs and configuration parameters  
✓ Interactive controls and workflow  
✓ Visualizations and their encoding  
✓ Mathematical calculations performed  
✓ Expected outputs and educational value  

This document serves as a comprehensive reference for implementing these simulations in Flutter or any other framework while preserving their educational effectiveness and interactive nature.
