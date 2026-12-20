# Indicator Expansion Plan

## Current State

### Currently Used in Charts (7 indicators):
- **RSI** - shown in dedicated RSI chart
- **MACD** - shown in dedicated MACD chart
- **Bollinger Bands** - available in price overlay selector
- **SMA** (12, 20, 50) - available in price overlay selector
- **EMA** (20) - available in price overlay selector

### UNUSED Indicators Available (40+ indicators):

**Overlap Studies (8 unused):**
- `ma` - Generic Moving Average
- `wma` - Weighted Moving Average
- `dema` - Double Exponential MA
- `tema` - Triple Exponential MA
- `trima` - Triangular MA
- `kama` - Kaufman Adaptive MA
- `t3` - Triple Exponential MA (T3)

**Momentum Indicators (26 unused):**
- `stoch` - Stochastic Oscillator (returns slowk, slowd)
- `stochf` - Stochastic Fast (returns fastk, fastd)
- `stochrsi` - Stochastic RSI (returns fastk, fastd)
- `mom` - Momentum
- `cci` - Commodity Channel Index
- `willr` - Williams %R
- `roc` - Rate of Change
- `rocp` - Rate of Change Percentage
- `rocr` - Rate of Change Ratio
- `rocr100` - Rate of Change Ratio 100 scale
- `ppo` - Percentage Price Oscillator
- `apo` - Absolute Price Oscillator
- `adx` - Average Directional Movement Index
- `adxr` - ADX Rating
- `aroon` - Aroon (returns aroon_down, aroon_up)
- `aroonosc` - Aroon Oscillator
- `bop` - Balance of Power
- `cmo` - Chande Momentum Oscillator
- `dx` - Directional Movement Index
- `mfi` - Money Flow Index
- `plus_di` - Plus Directional Indicator
- `minus_di` - Minus Directional Indicator
- `plus_dm` - Plus Directional Movement
- `minus_dm` - Minus Directional Movement
- `trix` - Triple Smooth EMA ROC
- `ultosc` - Ultimate Oscillator
- `imi` - Intraday Momentum Index
- `macdext` - MACD with controllable MA type
- `macdfix` - MACD Fix 12/26

**Volatility Indicators (8 unused):**
- `atr` - Average True Range
- `natr` - Normalized ATR
- `trange` - True Range
- `sar` - Parabolic SAR
- `sarext` - Parabolic SAR Extended
- `accbands` - Acceleration Bands (returns upper, middle, lower)
- `ht_trendline` - Hilbert Transform Trendline
- `mama` - MESA Adaptive MA (returns mama, fama)
- `mavp` - Moving Average with Variable Period
- `midpoint` - Midpoint over period
- `midprice` - Midpoint Price over period

**Volume Indicators (3 unused):**
- `obv` - On Balance Volume
- `ad` - Chaikin A/D Line
- `adosc` - Chaikin A/D Oscillator

---

## Implementation Approaches

### Approach 1: Expand the Existing Indicator Dropdown
Add more checkboxes to the current dropdown UI for the price overlay indicators.
- **Pros:** Simple, minimal UI changes
- **Cons:** Dropdown could get long
- **Implementation:** Add new indicators to backend API, add checkboxes to dropdown

### Approach 2: Categorized Indicator Panel
Create a collapsible side panel or modal that organizes indicators by category:
- Overlap Studies
- Momentum
- Volatility
- Volume
- **Pros:** Better organization, scalable
- **Cons:** More complex UI

### Approach 3: Additional Dedicated Charts
Some indicators deserve their own chart panel (like RSI and MACD have now):
- Stochastic Oscillator chart
- ATR/Volatility chart
- Volume Analysis chart (OBV, AD)
- ADX/Trend Strength chart
- **Pros:** Clear visualization, professional look
- **Cons:** Takes more screen space

### Approach 4: Tabbed Indicator Selector
Replace the simple dropdown with a tabbed interface where each tab is a category.
- **Pros:** Clean organization within existing space
- **Cons:** More complex interaction

### Approach 5: Quick Add/Favorites
Let users mark favorite indicators and show those prominently, with access to the full list in a settings modal.
- **Pros:** Personalized experience
- **Cons:** Requires persistence/storage

---

## Implementation Status

- [x] Approach 1: Expand Existing Dropdown (COMPLETED)
- [ ] Approach 2: Categorized Panel
- [x] Approach 3: Additional Charts (COMPLETED)
- [ ] Approach 4: Tabbed Selector
- [ ] Approach 5: Favorites System

---

## Approach 1 Implementation Details (Completed)

### Backend Changes (app.rb)
Added calculations for 17 new indicators:
- **Moving Averages:** WMA 20, DEMA 20, TEMA 20, KAMA 30
- **Momentum:** Stochastic (slowk/slowd), MOM 10, CCI 14, Williams %R 14, ROC 10, ADX 14
- **Volatility:** ATR 14
- **Volume:** OBV, A/D Line

### Frontend Changes (dashboard.erb)
- Updated `INDICATOR_CONFIG` with 4 new price overlay indicators
- Updated `VOLUME_INDICATOR_CONFIG` with OBV and A/D Line
- Reorganized dropdown menus into categorized sections
- Added CSS styles for scrollable dropdowns and section headers

### CSS Changes (style.css)
- Added `.dropdown-menu-scrollable` for overflow handling
- Added `.dropdown-section` for visual grouping
- Added `.dropdown-section-title` for category headers

### New Indicators Available in Price Chart (Line Mode):
| Category | Indicators |
|----------|-----------|
| Simple MA | SMA 12, SMA 20, SMA 50 |
| Exponential MA | EMA 20, DEMA 20, TEMA 20 |
| Other MA | WMA 20, KAMA 30 |
| Bollinger Bands | BB Upper, BB Middle, BB Lower |

### New Indicators Available in Volume Chart:
| Category | Indicators |
|----------|-----------|
| Moving Averages | SMA 12, SMA 20, SMA 50, EMA 12, EMA 20 |
| Volume Analysis | OBV, A/D Line |

### API Response Now Includes:
All indicators are returned in the `/api/indicators/:ticker` endpoint:
- Original: rsi, macd, bb_*, sma_*, ema_20, vol_sma_*, vol_ema_*
- New: wma_20, dema_20, tema_20, kama_30, stoch_slowk, stoch_slowd, mom_10, cci_14, willr_14, roc_10, adx_14, atr_14, obv, ad

---

## Approach 3 Implementation Details (Completed)

### New Dedicated Charts Added

Three new indicator charts were added to the Technical Indicators Grid:

#### 1. Stochastic Oscillator Chart
- **Indicator:** Stochastic (5,3,3)
- **Lines:** %K (slow), %D (slow)
- **Reference Lines:** Oversold (20), Overbought (80)
- **Scale:** 0-100
- **Colors:** %K (#00d4ff cyan), %D (#ffaa00 orange)
- **Use:** Momentum oscillator for overbought/oversold conditions

#### 2. CCI (Commodity Channel Index) Chart
- **Indicator:** CCI (14)
- **Reference Lines:** +100 (overbought), 0 (neutral), -100 (oversold)
- **Scale:** Unbounded (typically -200 to +200)
- **Color:** CCI (#a55eea purple)
- **Use:** Identifies cyclical trends and overbought/oversold levels

#### 3. ADX (Average Directional Index) Chart
- **Indicator:** ADX (14)
- **Reference Line:** 25 (strong trend threshold)
- **Scale:** 0-100
- **Color:** ADX (#fd9644 orange)
- **Use:** Measures trend strength (not direction)

### Dashboard Layout (Updated)

The Technical Indicators Grid now contains 5 charts:
1. RSI (14) - existing
2. MACD - existing
3. Stochastic (5,3,3) - NEW
4. CCI (14) - NEW
5. ADX (14) - NEW

### JavaScript Functions Added

- `renderStochChart()` - Renders Stochastic Oscillator
- `renderCCIChart()` - Renders CCI
- `renderADXChart()` - Renders ADX

All functions follow the same pattern:
1. Destroy existing chart instance
2. Check for valid indicator data
3. Filter out null/NaN values
4. Create reference lines as constant arrays
5. Configure ApexCharts options
6. Render chart

### Chart Variables Added

```javascript
let stochChart = null;
let cciChart = null;
let adxChart = null;
```

### All Indicators Now Charted

All calculated indicators now have dedicated charts:
- **RSI** (rsi) - Relative Strength Index
- **MACD** (macd, macd_signal, macd_hist) - Moving Average Convergence Divergence
- **Stochastic** (stoch_slowk, stoch_slowd) - Stochastic Oscillator
- **CCI** (cci_14) - Commodity Channel Index
- **ADX** (adx_14) - Average Directional Index
- **Williams %R** (willr_14) - Williams Percent Range
- **ATR** (atr_14) - Average True Range (volatility)
- **ROC** (roc_10) - Rate of Change percentage
- **Momentum** (mom_10) - Raw price momentum
