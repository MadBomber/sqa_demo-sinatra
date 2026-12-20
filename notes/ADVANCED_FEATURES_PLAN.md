# Advanced Features Plan

## Overview
This plan outlines the implementation of advanced technical analysis features including more charts, pattern recognition, signal alerts, customization, and additional SQA features.

---

## Phase 1: More Indicator Charts

### 1.1 Williams %R Chart
- **Indicator:** Williams %R (14)
- **Scale:** -100 to 0
- **Reference Lines:** -20 (overbought), -80 (oversold)
- **Use:** Momentum oscillator, inverse of Stochastic

### 1.2 ATR (Volatility) Chart
- **Indicator:** ATR (14)
- **Scale:** Dynamic (based on price volatility)
- **Use:** Measures volatility, helps set stop-losses

### 1.3 ROC (Rate of Change) Chart
- **Indicator:** ROC (10)
- **Scale:** Percentage centered around 0
- **Reference Line:** 0 (zero line)
- **Use:** Momentum oscillator showing price change rate

### 1.4 Momentum Chart
- **Indicator:** MOM (10)
- **Scale:** Price difference centered around 0
- **Reference Line:** 0 (zero line)
- **Use:** Raw price momentum

---

## Phase 2: Candlestick Pattern Recognition

### Available Patterns (61 total in SQA::TAI)

**High-Priority Patterns (most reliable/common):**
| Pattern | Signal | Description |
|---------|--------|-------------|
| Doji | Neutral | Indecision, potential reversal |
| Hammer | Bullish | Reversal at bottom |
| Shooting Star | Bearish | Reversal at top |
| Engulfing | Both | Strong reversal signal |
| Morning Star | Bullish | 3-candle bottom reversal |
| Evening Star | Bearish | 3-candle top reversal |
| Harami | Both | Reversal pattern |
| Three White Soldiers | Bullish | Strong uptrend continuation |
| Three Black Crows | Bearish | Strong downtrend continuation |
| Piercing | Bullish | Bottom reversal |
| Dark Cloud Cover | Bearish | Top reversal |
| Marubozu | Both | Strong momentum |

### Implementation Approach
1. Add pattern detection to backend API
2. Create "Pattern Alerts" section in dashboard
3. Show detected patterns with dates and signals
4. Optionally overlay pattern markers on price chart

---

## Phase 3: Signal Alerts System

### Indicator Threshold Alerts
| Indicator | Bullish Signal | Bearish Signal |
|-----------|---------------|----------------|
| RSI | Crosses above 30 | Crosses below 70 |
| Stochastic | %K crosses above %D below 20 | %K crosses below %D above 80 |
| CCI | Crosses above -100 | Crosses below +100 |
| Williams %R | Crosses above -80 | Crosses below -20 |
| MACD | Signal line crossover (positive) | Signal line crossover (negative) |
| ADX | Above 25 (trend strength) | Below 25 (no trend) |

### Moving Average Crossover Alerts
- Golden Cross: SMA 50 crosses above SMA 200
- Death Cross: SMA 50 crosses below SMA 200
- SMA/EMA crossovers at various periods

### Implementation Approach
1. Calculate signals in backend
2. Return signal summary in API response
3. Create "Signal Dashboard" section
4. Color-coded buy/sell/hold indicators

---

## Phase 4: Customization (Adjustable Periods)

### Configurable Indicators
| Indicator | Default | Range |
|-----------|---------|-------|
| RSI | 14 | 5-30 |
| SMA | 12/20/50 | 5-200 |
| EMA | 20 | 5-200 |
| MACD | 12,26,9 | Various |
| Stochastic | 5,3,3 | Various |
| CCI | 14 | 5-30 |
| ADX | 14 | 7-30 |
| ATR | 14 | 7-30 |
| Bollinger Bands | 20,2 | Period, StdDev |

### Implementation Approach
1. Add settings modal/panel
2. Store settings in localStorage
3. Pass custom periods to API
4. Refresh charts with new settings

---

## Phase 5: Additional SQA Features

### 5.1 Risk Metrics Panel
- Value at Risk (VaR)
- Sharpe Ratio
- Maximum Drawdown
- Volatility (standard deviation)
- Beta (vs market)

### 5.2 Market Analysis
- Market Regime Detection
- Seasonal Pattern Analysis
- Support/Resistance levels

### 5.3 Enhanced Strategy Backtesting
- More strategies from SQA
- Custom strategy parameters
- Performance comparison charts

---

## Implementation Priority

### Immediate (Phase 1 + 2)
1. Add Williams %R, ATR, ROC, Momentum charts
2. Add pattern recognition API and alerts panel

### Short-term (Phase 3)
3. Implement signal alerts system
4. Add signal dashboard

### Medium-term (Phase 4 + 5)
5. Add customization panel
6. Add risk metrics
7. Enhanced backtesting

---

## File Changes Required

### Backend (app.rb)
- Add pattern recognition calculations
- Add signal detection logic
- Add customizable period parameters
- Add risk metrics endpoint

### Frontend (dashboard.erb)
- New chart containers
- Pattern alerts section
- Signal dashboard section
- Settings panel/modal

### CSS (style.css)
- Pattern alert styling
- Signal indicator colors
- Settings panel styling

---

## Status Tracking

- [x] Phase 1: More Charts (COMPLETED)
  - [x] Williams %R
  - [x] ATR
  - [x] ROC
  - [x] Momentum
- [x] Phase 2: Pattern Recognition (COMPLETED)
  - [x] Backend pattern detection (12 patterns)
  - [x] Pattern alerts UI
- [x] Phase 3: Signal Alerts (COMPLETED)
  - [x] Threshold detection (RSI, Stochastic, CCI, Williams %R, ADX, MACD)
  - [x] Signal dashboard
- [ ] Phase 4: Customization
  - [ ] Settings panel
  - [ ] localStorage persistence
- [ ] Phase 5: SQA Features
  - [ ] Risk metrics
  - [ ] Market analysis

## Implementation Summary (Completed Features)

### Charts Added
- **9 Technical Indicator Charts:** RSI, MACD, Stochastic, CCI, ADX, Williams %R, ATR, ROC, Momentum
- All charts grouped with synchronized zoom/pan

### Pattern Recognition
- 12 candlestick patterns detected: Doji, Hammer, Shooting Star, Engulfing, Morning Star, Evening Star, Harami, Three White Soldiers, Three Black Crows, Piercing, Dark Cloud Cover, Marubozu
- Patterns returned via API with date, signal type (bullish/bearish/neutral), and strength
- UI displays up to 20 most recent patterns

### Signal Alerts
- Real-time signal detection based on indicator thresholds:
  - RSI: <30 buy, >70 sell
  - Stochastic: <20 buy, >80 sell, crossovers
  - CCI: <-100 buy, >100 sell
  - Williams %R: <-80 buy, >-20 sell
  - ADX: >25 strong trend
  - MACD: Bullish/Bearish crossovers
- Color-coded buy/sell/hold indicators
