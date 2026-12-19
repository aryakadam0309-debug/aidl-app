import 'package:flutter/material.dart';

import 'models.dart';

const _r1 = Reference(
  '[1] LeCun, Y., Bottou, L., Bengio, Y., & Haffner, P. (1998). Gradient-based learning applied to document recognition',
  'Proceedings of the IEEE, 86(11), 2278-2324',
);

const _r2 = Reference(
  '[2] Goodfellow, I., Bengio, Y., & Courville, A. (2016). Deep Learning',
  'MIT Press (textbook)',
);

const unit2Experiments = <Experiment>[
  Experiment(
    id: 201,
    code: 'DL-7',
    slug: 'handdrawn-digits',
    shortName: 'Hand-Drawn Digits',
    title: 'Hand-Drawn Digit Collector',
    tagline: 'Draw digits and build your own dataset',
    level: 'Beginner',
    topic: 'Deep Learning',
    icon: Icons.draw_rounded,
    gradient: [Color(0xFF667eea), Color(0xFF764ba2)],
    aim: 'Create a personal dataset of hand-drawn digits by drawing on a touch-based canvas, understanding the importance of diverse training data in machine learning.',
    outcomes: [
      'Draw digits on a digital canvas using touch or mouse input',
      'Understand how training datasets are collected and stored',
      'Create a balanced dataset with multiple samples per digit',
      'Recognize the importance of data diversity in machine learning',
    ],
    prerequisites: ['None'],
    unlocks: ['DL-5', 'DL-6'],
    theory: [
      TheorySection(
        'Training Data in Machine Learning',
        'Machine learning models learn patterns from examples. For digit recognition, we need many samples of handwritten digits (0-9) so the model can learn the variations in how different people write.',
      ),
      TheorySection(
        'The MNIST Dataset',
        'The Modified National Institute of Standards and Technology (MNIST) database is a classic dataset of 70,000 handwritten digits used for training machine learning models. Each digit is a 28×28 pixel grayscale image.',
        after: 'By creating your own hand-drawn dataset, you follow the same process researchers use to build training data, though on a smaller scale.',
      ),
      TheorySection(
        'Data Collection Best Practices',
        'Good datasets have several important properties:',
        bullets: [
          'Balance: roughly equal numbers of each class (digit)',
          'Diversity: different writing styles and variations',
          'Quality: clear, centered drawings that follow instructions',
          'Quantity: enough samples to capture variation (typically 30+ per digit)',
        ],
      ),
      TheorySection(
        'From Drawing to Data',
        'Your drawings are saved as 280×280 images. In a real machine learning pipeline, these would be:',
        bullets: [
          'Preprocessed (cropped, scaled, centered)',
          'Converted to grayscale',
          'Normalized to 0-1 range',
          'Resized to match the model input size (e.g., 28×28)',
        ],
        after: 'The simulation stores your drawings locally on your device using browser storage, so they persist between sessions.',
      ),
    ],
    assumptions: [
      'This is a data collection tool. The actual model training happens separately on a computer with appropriate machine learning software.',
      'All drawings are stored locally on your device and are not uploaded anywhere.',
    ],
    applications: [
      'Handwriting recognition systems (postal mail sorting, bank check processing)',
      'Educational tools for teaching children to write',
      'Digital note-taking applications with handwriting-to-text conversion',
      'Medical prescription reading systems',
    ],
    workedExample: TheorySection(
      'Example Collection Process',
      'Target: Create a dataset of 300 digits (30 of each digit 0-9)',
      bullets: [
        'Session 1 (Day 1): Draw 100 digits, trying to vary your writing style',
        'Session 2 (Day 2): Ask a friend to draw 100 digits to add diversity',
        'Session 3 (Day 3): Draw 100 more, filling in gaps for underrepresented digits',
        'Result: A diverse dataset ready for preprocessing and model training',
      ],
      after: 'The app automatically tracks how many samples you have of each digit and suggests which digit to draw next, helping you create a balanced dataset.',
    ),
    simLinks: [
      SimLink('Touch/Mouse Drawing', 'Natural input method for creating digit samples'),
      SimLink('Save Button', 'Stores your drawing with its label (the digit you drew)'),
      SimLink('Clear Button', 'Start over if your drawing needs improvement'),
      SimLink('Undo Last', 'Remove your most recent drawing from the dataset'),
      SimLink('Counter Display', 'Shows total drawings and per-digit counts'),
      SimLink('Suggested Digit', 'The app tells you which digit needs more samples'),
    ],
    callouts: [
      Callout(
        CalloutKind.tip,
        'Draw each digit big and centered on the canvas. This makes it easier to preprocess the images later.',
      ),
      Callout(
        CalloutKind.tip,
        'Try different writing styles: print, cursive, neat, messy. Diversity helps the model generalize better.',
      ),
      Callout(
        CalloutKind.mistake,
        'Drawing too small or in a corner makes preprocessing harder. Use the whole canvas space.',
      ),
      Callout(
        CalloutKind.takeaway,
        'Good datasets require time and care. Even professional ML projects spend significant effort on data collection and cleaning.',
      ),
    ],
    keyTerms: [
      'Dataset',
      'Training data',
      'Class balance',
      'Data diversity',
      'MNIST',
      'Preprocessing',
      'Ground truth label',
    ],
    glossary: {
      'Dataset': 'A collection of data points (here, digit images) used to train or evaluate a machine learning model.',
      'Training data': 'The portion of a dataset used to teach a model patterns. Typically 60-80% of all available data.',
      'Class balance': 'Having roughly equal numbers of samples for each category (digit 0-9). Prevents the model from being biased toward common classes.',
      'Data diversity': 'Variation in the dataset, such as different writing styles, sizes, and orientations. Helps models work for more people.',
      'MNIST': 'A famous dataset of 70,000 handwritten digits (28×28 pixels each) widely used for teaching machine learning.',
      'Preprocessing': 'Transforming raw data (your drawings) into a standard format the model can process, like cropping, scaling, and normalizing.',
      'Ground truth label': 'The correct answer for each data point. Here, the label is which digit (0-9) you intended to draw.',
    },
    preTest: [
      Question(
        'Why is data diversity important in machine learning datasets?',
        [
          'It helps the model work for different people and situations',
          'It makes the dataset larger',
          'It speeds up training',
          'It reduces the need for preprocessing',
        ],
        0,
        'Diverse data exposes the model to variations it will encounter in real use, improving generalization.',
      ),
      Question(
        'What does "class balance" mean in a digit dataset?',
        [
          'Having roughly equal numbers of each digit (0-9)',
          'Having exactly 100 samples total',
          'Having all drawings the same size',
          'Having digits drawn by one person only',
        ],
        0,
        'Balance means no digit is over- or under-represented, preventing bias in the trained model.',
      ),
      Question(
        'What is the typical size of MNIST digit images?',
        ['28×28 pixels', '280×280 pixels', '100×100 pixels', '512×512 pixels'],
        0,
        'MNIST uses 28×28 grayscale images, which is small but enough to recognize handwritten digits.',
      ),
    ],
    procedure: [
      ProcedureStep(
        'Open the simulation and observe the large digit displayed at the center (your target digit).',
        'The app shows which digit to draw. Initially, all counts are zero, so it will suggest digit 0.',
      ),
      ProcedureStep(
        'Use your finger (or mouse) to draw the displayed digit on the black canvas. Try to draw it large and centered.',
        'White lines appear as you draw. The canvas is 280×280 pixels and supports touch or mouse input.',
      ),
      ProcedureStep(
        'Tap "Save Drawing" when you are satisfied. If you make a mistake, tap "Clear" and try again.',
        'The counter increases and shows how many of each digit you have collected. The app suggests the next digit to draw.',
      ),
      ProcedureStep(
        'Draw 10 samples of each digit (100 total). Check the grid display to see which digits need more samples.',
        'The app automatically suggests the digit with the fewest samples, helping you balance your dataset.',
      ),
      ProcedureStep(
        'Experiment with "Undo Last" to remove your most recent drawing if you notice a mistake.',
        'The count decreases and the removed drawing is deleted from local storage.',
      ),
      ProcedureStep(
        'Close and reopen the app. Your saved drawings should still be there.',
        'Data persists in browser local storage, so you can collect samples across multiple sessions.',
      ),
    ],
    postTest: [
      Question(
        'How many samples per digit is recommended for a basic dataset?',
        ['30 or more', 'Exactly 10', 'Just 1 is enough', '1000 minimum'],
        0,
        'Around 30 samples per digit provides enough variation for a small educational dataset.',
      ),
      Question(
        'Where are your hand-drawn digits stored in this simulation?',
        [
          'Locally on your device in browser storage',
          'On a remote server',
          'In the cloud',
          'They are not stored; you must redraw them each time',
        ],
        0,
        'All data is stored locally using localStorage, ensuring privacy and persistence.',
      ),
      Question(
        'What preprocessing step is typically done to match your 280×280 drawings to the MNIST format?',
        [
          'Crop, scale to 20px, center, and place in a 28×28 image',
          'Rotate the image 90 degrees',
          'Convert to color',
          'Add a border around the digit',
        ],
        0,
        'Real preprocessing crops the drawing, scales the longest side to 20px, then centers it by center of mass in a 28×28 image.',
      ),
      Question(
        'If you have 50 samples of digit "1" but only 10 of digit "7", your dataset is…',
        [
          'Imbalanced; you should draw more 7s',
          'Perfect and ready to use',
          'Too small regardless of balance',
          'Balanced enough',
        ],
        0,
        'Class imbalance can bias the model. Aim for similar counts across all digits.',
      ),
      Question(
        'Why might you ask multiple people to draw digits for your dataset?',
        [
          'To increase diversity and help the model generalize to different writing styles',
          'To finish collecting data faster',
          'To make the app run better',
          'To reduce the total number of samples needed',
        ],
        0,
        'Different people write differently. More diversity = better generalization to new users.',
      ),
    ],
    references: [_r1, _r2],
  ),
];
