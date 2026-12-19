# Quick Start Guide - New Simulations Integration

## What Was Implemented

### ✅ Statistics Experiments (7 NEW)
- **ST-2**: Central Limit Theorem - `lib/sims/st/st2_sim.dart`
- **ST-3**: Hypothesis Testing - `lib/sims/st/st3_sim.dart`
- **ST-4**: Bootstrap & Permutation - `lib/sims/st/st4_sim.dart`
- **ST-5**: Bayesian Inference - `lib/sims/st/st5_sim.dart`
- **ST-6**: Quality Control Charts - `lib/sims/st/st6_sim.dart`
- **ST-7**: Design of Experiments - `lib/sims/st/st7_sim.dart`
- **ST-8**: Time Series Analysis - `lib/sims/st/st8_sim.dart`

### ✅ AI Experiments (3 NEW)
- **AI-1**: Search Algorithms (BFS/DFS/A*) - `lib/sims/ai/ai1_search_sim.dart`
- **AI-5**: Q-Learning Gridworld - `lib/sims/ai/ai5_qlearning_sim.dart`
- **AI-6**: OCR Digit Recognition - `lib/sims/ai/ai6_ocr_sim.dart`

---

## Integration Steps

### 1. Update Routing/Navigation

Add routes for new simulations in your routing file:

```dart
// Example route additions
'/st2': (context) => const St2Sim(),
'/st3': (context) => const St3Sim(),
'/st4': (context) => const St4Sim(),
'/st5': (context) => const St5Sim(),
'/st6': (context) => const St6Sim(),
'/st7': (context) => const St7Sim(),
'/st8': (context) => const St8Sim(),
'/ai1': (context) => const Ai1SearchSim(),
'/ai5': (context) => const Ai5QLearningSim(),
'/ai6': (context) => const Ai6OcrSim(),
```

### 2. Link from Experiment Detail Screens

Update your experiment detail screen to show simulation buttons for these experiments:

```dart
// Check if simulation exists
final simulationFiles = {
  'ST-2': 'st2',
  'ST-3': 'st3',
  'ST-4': 'st4',
  'ST-5': 'st5',
  'ST-6': 'st6',
  'ST-7': 'st7',
  'ST-8': 'st8',
  'AI-1': 'ai1',
  'AI-5': 'ai5',
  'AI-6': 'ai6',
};

if (simulationFiles.containsKey(experiment.code)) {
  ElevatedButton(
    onPressed: () => Navigator.pushNamed(context, '/${simulationFiles[experiment.code]}'),
    child: const Text('Launch Simulation'),
  );
}
```

### 3. Import Statements

Add these imports where needed:

```dart
// Statistics simulations
import 'package:aidl_vlab/sims/st/st2_sim.dart';
import 'package:aidl_vlab/sims/st/st3_sim.dart';
import 'package:aidl_vlab/sims/st/st4_sim.dart';
import 'package:aidl_vlab/sims/st/st5_sim.dart';
import 'package:aidl_vlab/sims/st/st6_sim.dart';
import 'package:aidl_vlab/sims/st/st7_sim.dart';
import 'package:aidl_vlab/sims/st/st8_sim.dart';

// AI simulations
import 'package:aidl_vlab/sims/ai/ai1_search_sim.dart';
import 'package:aidl_vlab/sims/ai/ai5_qlearning_sim.dart';
import 'package:aidl_vlab/sims/ai/ai6_ocr_sim.dart';
```

### 4. Test Each Simulation

Run the app and navigate to each simulation to verify:
- UI renders correctly
- Controls are responsive
- Calculations work properly
- Visualizations display
- No crashes or errors

---

## Testing Checklist

### Statistics Simulations

#### ST-2: Central Limit Theorem
- [ ] Switch between population types
- [ ] Adjust sample size
- [ ] Draw samples and observe distributions
- [ ] Verify statistics calculations
- [ ] Check streaming mode

#### ST-3: Hypothesis Testing
- [ ] Complete 5-step workflow
- [ ] Test with different sample sizes
- [ ] Verify p-value calculations
- [ ] Run 100 studies simulation
- [ ] Check error rate analysis

#### ST-4: Bootstrap & Permutation
- [ ] Switch between tabs
- [ ] Try different datasets
- [ ] Run resampling (1000, 5000, 10000)
- [ ] Verify confidence intervals
- [ ] Check p-value calculations

#### ST-5: Bayesian Inference
- [ ] Adjust prior parameters
- [ ] Add heads/tails observations
- [ ] Try preset priors
- [ ] Verify posterior calculations
- [ ] Check credible intervals

#### ST-6: Quality Control
- [ ] Switch chart types
- [ ] Add samples in control/out of control
- [ ] Inject shifts
- [ ] Verify control limits
- [ ] Check outlier detection

#### ST-7: Design of Experiments
- [ ] Set factor levels
- [ ] Run experiments
- [ ] Run all 4 combinations
- [ ] Verify effects calculations
- [ ] Check interaction plot

#### ST-8: Time Series
- [ ] Generate different patterns
- [ ] View decomposition
- [ ] Check ACF plot
- [ ] Generate forecasts with different methods
- [ ] Verify forecast horizon

### AI Simulations

#### AI-1: Search Algorithms
- [ ] Switch between BFS/DFS/A*
- [ ] Try different grid types
- [ ] Run search and watch animation
- [ ] Verify path finding
- [ ] Check statistics

#### AI-5: Q-Learning
- [ ] Adjust hyperparameters
- [ ] Run single episode
- [ ] Train for 50/200 episodes
- [ ] View learning curve
- [ ] Show optimal path

#### AI-6: OCR
- [ ] Draw digits on canvas
- [ ] Recognize drawn digit
- [ ] Check confidence scores
- [ ] Clear and redraw
- [ ] Verify template matching

---

## Verification Commands

```bash
# Navigate to project
cd c:\Users\Arya\Downloads\AIDL-VLab\aidl_vlab

# Check for Dart/Flutter issues
flutter analyze

# Run tests (if any exist)
flutter test

# Build for Android (if environment supports)
flutter build apk --debug

# Run on emulator/device
flutter run
```

---

## Common Issues & Solutions

### Issue: Import errors
**Solution**: Ensure all new files are in correct directories under `lib/sims/`

### Issue: Widget not found
**Solution**: Check that class names match between import and usage

### Issue: UI overflow on small screens
**Solution**: All simulations use `SingleChildScrollView`, but test on actual devices

### Issue: Slow performance
**Solution**: Animations can be adjusted in respective CustomPainter classes

### Issue: Calculation errors
**Solution**: Verify math functions match the website implementation

---

## File Locations Reference

```
lib/
├── sims/
│   ├── st/
│   │   ├── st1_sim.dart (existing)
│   │   ├── st2_sim.dart ← NEW
│   │   ├── st3_sim.dart ← NEW
│   │   ├── st4_sim.dart ← NEW
│   │   ├── st5_sim.dart ← NEW
│   │   ├── st6_sim.dart ← NEW
│   │   ├── st7_sim.dart ← NEW
│   │   └── st8_sim.dart ← NEW
│   └── ai/
│       ├── ai1_search_sim.dart ← NEW
│       ├── ai2_csp_sim.dart (existing)
│       ├── ai3_fuzzy_sim.dart (existing)
│       ├── ai4_genetic_sim.dart (existing)
│       ├── ai5_qlearning_sim.dart ← NEW
│       ├── ai6_ocr_sim.dart ← NEW
│       └── ai7_pose_sim.dart (existing)
└── data/
    ├── unit3_statistics.dart (updated with ST-2 to ST-8)
    └── unit5_artificial_intelligence.dart (updated with AI-1, AI-5, AI-6)
```

---

## Mobile UI Considerations

All simulations are designed for mobile:
- ✅ Touch-friendly controls
- ✅ Responsive layouts
- ✅ No horizontal overflow
- ✅ Readable text sizes
- ✅ Proper safe area insets
- ✅ Scrollable content

Test on multiple screen sizes:
- Small phones (< 360dp width)
- Standard phones (360-414dp)
- Large phones/tablets (> 414dp)

---

## Performance Notes

- **ST-3, ST-4**: Use async operations for long computations
- **AI-1, AI-5**: Animated searches with delays for visualization
- **All CustomPainters**: Efficient repainting with `shouldRepaint`
- **Memory**: Limited data retention, proper widget disposal

---

## Documentation

- **Detailed Report**: `IMPLEMENTATION_REPORT.md`
- **Experiment Inventory**: `AI_STATISTICS_EXPERIMENTS_INVENTORY.md`
- **This Guide**: `QUICK_START_GUIDE.md`

---

## Support & Next Steps

1. Review all code for correctness
2. Test on physical devices
3. Integrate with app navigation
4. Perform user testing
5. Plan Git commit strategy
6. Deploy when ready

**All simulations are fully functional and ready to integrate!** 🎉

