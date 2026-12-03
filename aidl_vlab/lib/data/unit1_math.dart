import 'package:flutter/material.dart';

import 'models.dart';

const _r1 = Reference(
  '[1] Strang, G. (1993). The Fundamental Theorem of Linear Algebra',
  'The American Mathematical Monthly, 100(9), 848–855',
);
const _r2 = Reference(
  '[2] Ypma, T. J. (1995). Historical development of the Newton–Raphson method',
  'SIAM Review, 37(4), 531–551. doi:10.1137/1037125',
);
const _r3 = Reference(
  "[3] Cauchy, A.-L. (1847). Méthode générale pour la résolution des systèmes d'équations simultanées",
  "Comptes Rendus de l'Académie des Sciences, 25, 536–538 (classical source)",
);
const _r4 = Reference('[4] Ruder, S. (2016). An overview of gradient descent optimization algorithms', 'arXiv:1609.04747');
const _r5 = Reference(
  '[5] Sutskever, I., Martens, J., Dahl, G., and Hinton, G. (2013). On the importance of initialization and momentum in deep learning',
  'Proceedings of the 30th ICML, PMLR 28(3), 1139–1147',
);
const _r6 = Reference(
  '[6] Polyak, B. T. (1964). Some methods of speeding up the convergence of iteration methods',
  'USSR Computational Mathematics and Mathematical Physics, 4(5), 1–17 (classical source)',
);
const _r7 = Reference(
  '[7] Jolliffe, I. T., and Cadima, J. (2016). Principal component analysis: a review and recent developments',
  'Philosophical Transactions of the Royal Society A, 374(2065), 20150202',
);
const _r8 = Reference(
  '[8] Brin, S., and Page, L. (1998). The anatomy of a large-scale hypertextual Web search engine',
  'Computer Networks and ISDN Systems, 30(1–7), 107–117',
);
const _r9 = Reference(
  '[9] Dauphin, Y. N., Pascanu, R., Gulcehre, C., Cho, K., Ganguli, S., and Bengio, Y. (2014). Identifying and attacking the saddle point problem in high-dimensional non-convex optimization',
  'Advances in Neural Information Processing Systems 27; arXiv:1406.2572',
);
const _r10 = Reference(
  '[10] Kingma, D. P., and Ba, J. (2015). Adam: A method for stochastic optimization',
  'International Conference on Learning Representations (ICLR); arXiv:1412.6980',
);
const _r11 = Reference(
  '[11] Li, H., Xu, Z., Taylor, G., Studer, C., and Goldstein, T. (2018). Visualizing the loss landscape of neural nets',
  'Advances in Neural Information Processing Systems 31; arXiv:1712.09913',
);
const _r12 = Reference('[12] Boyd, S., and Vandenberghe, L. (2004). Convex Optimization', 'Cambridge University Press (textbook)');
const _r13 = Reference('[13] Burden, R. L., and Faires, J. D. Numerical Analysis', 'Cengage Learning (textbook)');
const _r14 = Reference('[14] Strang, G. Introduction to Linear Algebra', 'Wellesley-Cambridge Press (textbook)');

const unit1Experiments = <Experiment>[
  Experiment(
    id: 101,
    code: 'MA-1',
    slug: 'linear-algebra',
    shortName: 'Linear Algebra',
    title: 'Linear Algebra Visualizer',
    tagline: 'See a 2x2 matrix deform the plane',
    level: 'Beginner',
    topic: 'Math',
    icon: Icons.grid_4x4_rounded,
    gradient: [Color(0xFF26A69A), Color(0xFF00695C)],
    aim: 'Understand a 2x2 matrix as a transformation of the plane: see where it sends the basis vectors, what its determinant and trace mean, and why the order of matrix multiplication matters.',
    outcomes: [
      'Describe a data point as a vector and a data set as a matrix',
      'Explain a 2x2 matrix as a transformation of the plane, using what it does to the basis vectors',
      'Compute and interpret the determinant and trace',
      'Predict the effect of composing two matrices and explain why the order matters',
    ],
    prerequisites: ['None'],
    unlocks: ['MA-4', 'ML-3', 'DL-5', 'DL-6'],
    theory: [
      TheorySection(
        'Vectors and matrices',
        'A vector in the plane is an ordered pair v = (x, y). It can be read as a point, or as an arrow from the origin. In machine learning a data point with n features is a vector in n dimensions, and a data set of m points is an m x n matrix.',
      ),
      TheorySection(
        'A matrix is a transformation',
        'A 2x2 matrix A transforms every vector v into a new vector T(v) = Av. The transformation is linear: it satisfies T(u + v) = T(u) + T(v) and T(cv) = cT(v). The key idea the simulation shows is that the columns of A are where the basis vectors land.',
        equation: 'A = [ a  b ; c  d ]\ne₁ = (1, 0) → Ae₁ = (a, c)\ne₂ = (0, 1) → Ae₂ = (b, d)\nAv = x·(first column) + y·(second column)',
        equationCaption: 'Columns are images of the basis vectors',
        after: 'Because the grid is carried along with the basis vectors, a linear transformation keeps the origin fixed, maps straight lines to straight lines, and keeps parallel lines parallel and evenly spaced.',
      ),
      TheorySection(
        'Standard transformations',
        'Each standard transformation has a simple matrix. Try each one as a preset in the simulation.',
        table: TheoryTable([
          ['Transformation', 'Matrix', 'Effect on the unit square'],
          ['Scaling', '[ sx 0 ; 0 sy ]', 'Stretches by sx horizontally and sy vertically'],
          ['Rotation by θ', '[ cos θ  −sin θ ; sin θ  cos θ ]', 'Rotates about the origin; area unchanged'],
          ['Shear', '[ 1 k ; 0 1 ]', 'Slants the square into a parallelogram; area unchanged'],
          ['Reflection (x-axis)', '[ 1 0 ; 0 −1 ]', 'Flips the square; orientation reverses'],
        ]),
      ),
      TheorySection(
        'Determinant and trace',
        'Determinant: the signed factor by which areas change. |det A| = 2 means the unit square becomes a parallelogram of area 2. A negative sign means orientation is flipped. If det A = 0 the plane collapses onto a line (or a point) and A has no inverse.',
        equation: 'det A = ad − bc          tr A = a + d',
        equationCaption: 'Determinant and trace',
        after: 'Trace: the sum of the diagonal entries. Together, det A and tr A summarise the matrix: they equal the product and the sum of its eigenvalues, which is the link to MA-4.',
      ),
      TheorySection(
        'Composition and inverse',
        'Applying B first and then A gives the single matrix AB. Matrix multiplication is not commutative in general, so AB and BA usually describe different transformations. Determinants multiply: det(AB) = det(A)·det(B). The inverse undoes a transformation and exists only if det A ≠ 0.',
        equation: 'A⁻¹ = (1 / (ad − bc)) · [ d  −b ; −c  a ]',
        equationCaption: 'Inverse of a 2x2 matrix',
        after: 'Strang [1] presents the same ideas through four fundamental subspaces (column space, row space, null space, left null space). For a singular 2x2 matrix, the column space is only a line, which is exactly the collapsed grid the simulation draws when det A = 0.',
      ),
    ],
    assumptions: [
      'Only linear maps are shown. A translation (shift) is not linear because it moves the origin; neural network layers use Wx + b, which adds such a shift.',
      'The experiment is limited to 2x2 real matrices so that the whole transformation can be drawn. The same rules hold in higher dimensions.',
    ],
    applications: [
      'Computer graphics: rotation, scaling and shearing of images and 3D models.',
      'Machine learning: data matrices, PCA (ML-3), and the weight matrices of neural network layers (DL-2, DL-5, DL-6).',
    ],
    workedExample: TheorySection(
      'Worked example',
      'Let A = [2 1; 0 1]. Then Ae₁ = (2, 0) and Ae₂ = (1, 1). The unit square becomes a parallelogram with area 2. This agrees with det A = 2·1 − 1·0 = 2, and tr A = 3.',
      after: 'Order matters. Take the shear A = [1 1; 0 1] and the 90° rotation B = [0 −1; 1 0]. Then AB = [1 −1; 1 0] but BA = [0 −1; 1 1]. The two products differ, so "shear then rotate" is not the same as "rotate then shear".',
    ),
    simLinks: [
      SimLink('Edit the matrix entries', 'Entries a, b, c, d define where the basis vectors land'),
      SimLink('Drag the basis vectors', 'The columns of A are the images of e₁ and e₂'),
      SimLink('Unit square and grid', 'Linearity: lines stay lines, parallels stay parallel'),
      SimLink('Determinant read-out', 'Area scale factor and orientation; zero means collapse'),
      SimLink('Trace read-out', 'Sum of diagonal entries; sum of eigenvalues (MA-4)'),
      SimLink('Compose two matrices', 'The product AB and the effect of order'),
    ],
    callouts: [
      Callout(CalloutKind.mistake, 'Assuming AB = BA. Use the composition view to test it with a shear and a rotation.'),
      Callout(CalloutKind.tip, 'Read a matrix column by column. Each column answers the question "where does this basis vector go?"'),
      Callout(
        CalloutKind.takeaway,
        'A matrix is a recipe for deforming space. The determinant measures the area change, and composition is multiplication in a fixed order.',
      ),
    ],
    keyTerms: ['Vector', 'Linear transformation', 'Basis vector', 'Determinant', 'Trace', 'Composition', 'Inverse'],
    glossary: {
      'Vector': 'An ordered pair v = (x, y), read as a point or as an arrow from the origin. A data point with n features is a vector in n dimensions.',
      'Linear transformation': 'A map T with T(u + v) = T(u) + T(v) and T(cv) = cT(v). It keeps the origin fixed, maps lines to lines and keeps parallel lines parallel.',
      'Basis vector': 'e₁ = (1, 0) and e₂ = (0, 1). The columns of A are where these two vectors land: Ae₁ = (a, c), Ae₂ = (b, d).',
      'Determinant': 'det A = ad − bc: the signed factor by which areas change. Negative means orientation is flipped; zero means the plane collapses and A has no inverse.',
      'Trace': 'tr A = a + d, the sum of the diagonal entries. It equals the sum of the eigenvalues (MA-4).',
      'Composition': 'Applying B first and then A gives the single matrix AB. In general AB ≠ BA, and det(AB) = det(A)·det(B).',
      'Inverse': 'A⁻¹ = (1 / (ad − bc)) · [d −b; −c a]. It undoes the transformation and exists only if det A ≠ 0.',
    },
    preTest: [
      Question(
        'A data set of m points, each with n features, is stored as…',
        ['An m x n matrix', 'A single number', 'An n-dimensional vector', 'A 2x2 matrix'],
        0,
        'Each data point is a vector with n features; stacking m of them gives an m x n matrix.',
      ),
      Question(
        'For A = [a b; c d], where does the basis vector e₁ = (1, 0) land?',
        ['(a, c), the first column', '(a, b), the first row', '(b, d), the second column', 'It stays at (1, 0)'],
        0,
        'Ae₁ = (a, c): the first column of A is the image of e₁.',
      ),
      Question(
        'Which of these is NOT a linear transformation of the plane?',
        ['Rotation about the origin', 'Shear', 'Translation (shift) by (1, 0)', 'Scaling'],
        2,
        'A translation moves the origin, so it is not linear.',
      ),
    ],
    procedure: [
      ProcedureStep(
        'Tap the "Identity" preset, then drag the amber arrow tip (Ae₁) to (2, 0).',
        'The grid stretches horizontally; det reads 2.00 and the unit square doubles in area.',
      ),
      ProcedureStep(
        'Set a = 2, b = 1, c = 0, d = 1 with the sliders (the worked example).',
        'Ae₁ = (2, 0) and Ae₂ = (1, 1); det = 2, tr = 3 and the square becomes a parallelogram of area 2.',
      ),
      ProcedureStep('Tap the "Reflect" preset.', 'The square flips: det = −1 and the read-out says the orientation is flipped.'),
      ProcedureStep(
        'Tap "Singular", or drag Ae₂ onto the line through Ae₁.',
        'The whole plane collapses onto a line, det = 0 and the panel shows "No inverse".',
      ),
      ProcedureStep(
        'Tap "Shear", switch on Compose, pick B = Rotate 90° and toggle between AB and BA.',
        'AB = [1 −1; 1 0] and BA = [0 −1; 1 1]. The two pictures differ, so the order matters.',
      ),
      ProcedureStep(
        'Press ▶ Animate.',
        'The grid morphs from the identity into the final transformation; in Compose mode the first matrix is applied first.',
      ),
    ],
    postTest: [
      Question(
        'What is det A for A = [2 1; 0 1]?',
        ['2', '1', '3', '0'],
        0,
        'det A = 2·1 − 1·0 = 2, so the unit square becomes a parallelogram of area 2.',
      ),
      Question(
        'det A = −1.5 means the unit square…',
        [
          'becomes area 1.5 with its orientation flipped',
          'collapses to a line',
          'becomes area 1.5 with its orientation kept',
          'becomes area 0.5',
        ],
        0,
        '|det A| is the area scale factor; the negative sign means orientation is flipped.',
      ),
      Question(
        'For the shear A = [1 1; 0 1] and the 90° rotation B = [0 −1; 1 0], which statement is true?',
        ['AB = [1 −1; 1 0] and BA = [0 −1; 1 1], so AB ≠ BA', 'AB = BA', 'AB is singular', 'BA = A'],
        0,
        'Matrix multiplication is not commutative: shear-then-rotate differs from rotate-then-shear.',
      ),
      Question(
        'When does a 2x2 matrix A have no inverse?',
        ['When det A = 0', 'When tr A = 0', 'When a = d', 'When A is a rotation'],
        0,
        'det A = 0 means the plane collapses onto a line or point, which cannot be undone.',
      ),
      Question(
        'If det A = 2 and det B = 3, then det(AB) is…',
        ['6', '5', '1.5', 'It depends on the order'],
        0,
        'Determinants multiply: det(AB) = det(A)·det(B) = 6, whichever order is used.',
      ),
    ],
    references: [_r1, _r14],
  ),

  Experiment(
    id: 102,
    code: 'MA-2',
    slug: 'numerical-methods',
    shortName: 'Root Finding',
    title: 'Numerical Methods: Bisection and Newton-Raphson',
    tagline: 'Solve f(x) = 0 by halving and by tangents',
    level: 'Beginner',
    topic: 'Math',
    icon: Icons.ssid_chart_rounded,
    gradient: [Color(0xFF42A5F5), Color(0xFF1565C0)],
    aim: 'Solve f(x) = 0 numerically with bisection and Newton-Raphson, compare their speed and reliability, and recognise when Newton-Raphson fails.',
    outcomes: [
      'State the root-finding problem f(x) = 0 and explain what an iteration is',
      'Carry out bisection and Newton-Raphson steps by hand',
      'Compare the two methods on speed, cost and reliability',
      'Recognise failure cases such as a zero derivative and cycling',
    ],
    prerequisites: ['None'],
    unlocks: ['MA-3'],
    theory: [
      TheorySection(
        'Iteration and error',
        'Many equations cannot be solved with a formula. A numerical method instead builds a sequence x₀, x₁, x₂, … that approaches a root r, where f(r) = 0. The error after n steps is eₙ = |xₙ − r|.',
        equation: '|xₙ₊₁ − xₙ| < tol   or   |f(xₙ)| < tol',
        equationCaption: 'Stopping rule',
      ),
      TheorySection(
        'Bisection',
        'Bisection needs a continuous function and an interval [a, b] with f(a)·f(b) < 0. By the Intermediate Value Theorem a root lies inside. Each step takes the midpoint and keeps the half in which the sign still changes.',
        equation: 'c = (a + b) / 2\nif f(a)·f(c) < 0 then b ← c, otherwise a ← c\ninterval length after n steps = (b − a) / 2ⁿ\nsteps needed for tolerance ε:  n ≥ log₂((b − a) / ε)',
        equationCaption: 'Bisection step',
        after: 'Bisection is slow but certain: the error bound halves every step (linear convergence), and it cannot fail once a valid bracket is given.',
      ),
      TheorySection(
        'Newton-Raphson',
        'Newton-Raphson replaces the curve by its tangent line at the current point and jumps to where that line crosses the x-axis. The tangent at xₙ is y = f(xₙ) + f′(xₙ)(x − xₙ). Setting y = 0 gives the update:',
        equation: 'xₙ₊₁ = xₙ − f(xₙ) / f′(xₙ)\nnear a simple root r:  eₙ₊₁ ≈ ( f″(r) / (2 f′(r)) ) · eₙ²',
        equationCaption: 'Newton-Raphson update and error',
        after: 'The squared error means quadratic convergence: close to the root, the number of correct digits roughly doubles each step. Ypma [2] traces how the method developed through Newton, Raphson and Simpson, and shows that Simpson gave the first general form that applies to non-polynomial equations, which is why the name varies between books.',
      ),
      TheorySection(
        'Comparison',
        'The two methods trade speed against certainty.',
        table: TheoryTable([
          ['Property', 'Bisection', 'Newton-Raphson'],
          ['Needs', 'Bracket with a sign change', 'Derivative f′ and a start point'],
          ['Convergence', 'Linear (error halves)', 'Quadratic near a simple root'],
          ['Guaranteed?', 'Yes, for continuous f with a valid bracket', 'No; depends on the start point'],
          ['Cost per step', 'One function evaluation', 'One f and one f′ evaluation'],
          ['Typical failure', 'Bracket without a sign change', 'f′ = 0, cycling, divergence'],
        ]),
      ),
      TheorySection(
        'Failure cases for Newton-Raphson',
        'Newton-Raphson can fail in several ways:',
        bullets: [
          'Zero derivative: if f′(xₙ) = 0 the tangent is horizontal and the update divides by zero.',
          'Cycling: for f(x) = x³ − 2x + 2 starting at x₀ = 0, the iterates alternate 0, 1, 0, 1, … and never converge.',
          'Divergence or a distant root: a start point near a flat region sends the iterate far away.',
          "Repeated roots: if f′(r) = 0 at the root itself, convergence slows to linear.",
        ],
      ),
    ],
    assumptions: [
      'Bisection requires continuity and a sign change; it finds one root in the bracket and cannot detect roots where the curve touches zero without crossing.',
      'Computers use finite precision. A tolerance below about 2×10⁻¹⁶ (double precision) cannot be reached, so the error curve flattens at that level.',
    ],
    applications: [
      'Calculating square roots and other functions in software and hardware.',
      'Engineering design equations that have no closed form.',
      "Optimization: applying Newton's method to f′ finds stationary points, which leads to the second-order methods mentioned in MA-5.",
    ],
    workedExample: TheorySection(
      'Worked example: solve x² − 2 = 0 (root √2 ≈ 1.414214)',
      'Newton-Raphson from x₀ = 1 and bisection on [1, 2], four steps each:',
      table: TheoryTable([
        ['Step', 'Newton-Raphson from x₀ = 1', 'Bisection on [1, 2]'],
        ['1', 'x₁ = 1.500000', 'midpoint 1.5, f > 0, keep [1, 1.5]'],
        ['2', 'x₂ = 1.416667', 'midpoint 1.25, f < 0, keep [1.25, 1.5]'],
        ['3', 'x₃ = 1.414216', 'midpoint 1.375, f < 0, keep [1.375, 1.5]'],
        ['4', 'x₄ = 1.414214', 'midpoint 1.4375, f > 0, keep [1.375, 1.4375]'],
      ]),
      after: 'After four steps Newton-Raphson matches √2 to six decimal places, while the bisection interval has width 0.0625. This is the same gap that the log-scale error plot shows.',
    ),
    simLinks: [
      SimLink('Function, start point or interval', 'The problem f(x) = 0 and the choice of method input'),
      SimLink('Interval halving animation', 'Bisection: (b − a) / 2ⁿ'),
      SimLink('Tangent line animation', 'Newton-Raphson update from the tangent at xₙ'),
      SimLink('Tolerance', 'The stopping rule and the precision limit'),
      SimLink('Error vs iteration (log scale)', 'Linear (straight line) versus quadratic (rapid drop) convergence'),
      SimLink('Failure cases', 'Zero derivative and cycling'),
    ],
    callouts: [
      Callout(
        CalloutKind.mistake,
        'Assuming Newton-Raphson is always faster. It is faster near the root, but a poor start can make it fail where bisection still succeeds.',
      ),
      Callout(
        CalloutKind.tip,
        'The log scale turns "error halves each step" into a straight line, so you can compare the two methods by the steepness of their curves.',
      ),
      Callout(
        CalloutKind.takeaway,
        'Bisection trades speed for certainty; Newton-Raphson trades certainty for speed. Practical solvers combine both.',
      ),
    ],
    keyTerms: ['Root', 'Iteration', 'Tolerance', 'Bracket', 'Linear convergence', 'Quadratic convergence', 'Cycling'],
    glossary: {
      'Root': 'A value r with f(r) = 0.',
      'Iteration':
          'One step of a method that builds a sequence x₀, x₁, x₂, … approaching the root. The error after n steps is eₙ = |xₙ − r|.',
      'Tolerance': 'The stopping threshold: stop when |xₙ₊₁ − xₙ| < tol or |f(xₙ)| < tol. Below about 2×10⁻¹⁶ it cannot be reached in double precision.',
      'Bracket': 'An interval [a, b] with f(a)·f(b) < 0. For a continuous f, a root lies inside (Intermediate Value Theorem).',
      'Linear convergence': 'The error shrinks by a constant factor each step; bisection halves it. On a log plot this is a straight line.',
      'Quadratic convergence': 'eₙ₊₁ ≈ C·eₙ²: near the root the number of correct digits roughly doubles each step, as in Newton-Raphson.',
      'Cycling': 'The iterates repeat without converging, e.g. 0, 1, 0, 1, … for x³ − 2x + 2 from x₀ = 0.',
    },
    preTest: [
      Question(
        'Bisection needs an interval [a, b] in which…',
        ['f(a)·f(b) < 0', 'f(a) = f(b)', "f′(a) = 0", 'a and b are both roots'],
        0,
        'A sign change guarantees a root inside for a continuous function.',
      ),
      Question(
        'The Newton-Raphson update is…',
        ['xₙ₊₁ = xₙ − f(xₙ)/f′(xₙ)', 'xₙ₊₁ = (a + b)/2', 'xₙ₊₁ = xₙ − f′(xₙ)', 'xₙ₊₁ = xₙ · f(xₙ)'],
        0,
        'It jumps to where the tangent line at xₙ crosses the x-axis.',
      ),
      Question(
        'A numerical root-finding method usually stops when…',
        [
          'the step or the residual is below a tolerance',
          'exactly 10 steps have been taken',
          'f(x) becomes negative',
          'the derivative becomes zero',
        ],
        0,
        'Stop when |xₙ₊₁ − xₙ| < tol or |f(xₙ)| < tol.',
      ),
    ],
    procedure: [
      ProcedureStep(
        'Keep f(x) = x² − 2 with Newton-Raphson selected and x₀ = 1. Press Step four times.',
        'x₁ = 1.500000, x₂ = 1.416667, x₃ = 1.414216, x₄ = 1.414214, as in the worked example.',
      ),
      ProcedureStep(
        'Switch the view to Bisection (interval [1, 2]) and read the same four steps in the table.',
        'The kept brackets are [1, 1.5], [1.25, 1.5], [1.375, 1.5] and [1.375, 1.4375].',
      ),
      ProcedureStep(
        'Press ▶ Run and look at the error plot (log scale).',
        'Bisection falls along a straight line (linear); Newton-Raphson drops sharply (quadratic).',
      ),
      ProcedureStep(
        'Lower the tolerance to 10⁻¹⁵, then Reset and Run again.',
        'Both methods need more steps and the error flattens near 10⁻¹⁶, the limit of double precision.',
      ),
      ProcedureStep('Choose f(x) = x³ − 2x + 2 and keep x₀ = 0.', 'Newton-Raphson cycles 0, 1, 0, 1, … and a cycling warning appears.'),
      ProcedureStep(
        'Choose x² − 2 again and set x₀ = 0, then set the bracket to [1.5, 2].',
        'f′(0) = 0 gives a zero-derivative warning; the bracket has no sign change, so bisection refuses to start.',
      ),
    ],
    postTest: [
      Question(
        'Bisection on [1, 2] for x² − 2: which interval is kept after 3 steps?',
        ['[1.375, 1.5]', '[1.25, 1.5]', '[1.375, 1.4375]', '[1, 1.5]'],
        0,
        'Midpoints 1.5 (f > 0), 1.25 (f < 0), 1.375 (f < 0) leave [1.375, 1.5].',
      ),
      Question('Newton-Raphson on x² − 2 from x₀ = 1 gives x₁ = …', ['1.5', '1.25', '1.4167', '2'], 0, 'x₁ = 1 − (1 − 2)/(2·1) = 1.5.'),
      Question(
        'Starting from an interval of length 1, how many bisection steps guarantee a width of at most 0.001?',
        ['10', '3', '100', '1000'],
        0,
        'n ≥ log₂(1 / 0.001) ≈ 9.97, so 10 steps.',
      ),
      Question(
        'For f(x) = x³ − 2x + 2 with x₀ = 0, Newton-Raphson…',
        ['cycles 0, 1, 0, 1, … and never converges', 'converges in one step', 'diverges to infinity', 'finds a root at x = 0'],
        0,
        'f(0)/f′(0) = 2/(−2) gives x₁ = 1; f(1)/f′(1) = 1/1 gives x₂ = 0 again.',
      ),
      Question(
        'Near a simple root, Newton-Raphson converges…',
        [
          'quadratically: correct digits roughly double each step',
          'linearly: the error halves each step',
          'more slowly than bisection',
          'only if f′ = 0',
        ],
        0,
        'eₙ₊₁ ≈ (f″(r) / 2f′(r)) · eₙ², which is quadratic convergence.',
      ),
    ],
    references: [_r2, _r13],
  ),

  Experiment(
    id: 103,
    code: 'MA-3',
    slug: 'gradient-descent',
    shortName: 'Gradient Descent',
    title: 'Calculus and Gradient Descent',
    tagline: 'Roll downhill with a learning rate and momentum',
    level: 'Beginner',
    topic: 'Math',
    icon: Icons.trending_down_rounded,
    gradient: [Color(0xFFAB47BC), Color(0xFF6A1B9A)],
    aim: 'Use the derivative to walk downhill: run gradient descent with and without momentum on a function with two minima, and see how the learning rate and start point decide where the run ends.',
    outcomes: [
      'Interpret the derivative as slope and the gradient as the direction of steepest increase',
      'Apply the gradient descent update and explain the role of the learning rate',
      'Explain how momentum changes the path',
      'Classify a run as converged, diverged or stalled in a local minimum',
    ],
    prerequisites: ['MA-2 · Numerical Methods'],
    unlocks: ['MA-5', 'ST-1', 'DL-1', 'DL-2'],
    theory: [
      TheorySection(
        'Derivative and gradient',
        'The derivative is the slope of the curve. A positive slope means f rises as x increases. For several variables the gradient ∇f points in the direction of steepest increase, so −∇f is the direction of steepest decrease. Points where f′(x) = 0 are critical points; the sign of f″(x) tells a minimum (f″ > 0) from a maximum (f″ < 0).',
        equation: "f′(x) = lim (h→0) [ f(x + h) − f(x) ] / h\n∇f = ( ∂f/∂x₁, …, ∂f/∂xₙ )",
        equationCaption: 'Derivative and gradient',
      ),
      TheorySection(
        'Gradient descent',
        'Gradient descent repeatedly steps downhill. The idea goes back to Cauchy [3]; Ruder [4] gives a modern overview of its variants and their use in training neural networks.',
        equation: 'xₖ₊₁ = xₖ − η · f′(xₖ)',
        equationCaption: 'η = learning rate (step size), k = iteration number',
      ),
      TheorySection(
        'Momentum',
        'Momentum, introduced by Polyak [6], keeps a velocity v that accumulates past gradients. A common form is:',
        equation: 'vₖ₊₁ = β · vₖ − η · f′(xₖ)\nxₖ₊₁ = xₖ + vₖ₊₁',
        equationCaption: 'β ∈ [0, 1) = momentum coefficient; β = 0 gives plain gradient descent',
        after: 'Where gradients keep pointing the same way, velocity builds up and progress speeds up; where gradients alternate in sign, the terms partly cancel and oscillation is damped. The cost is overshoot. Sutskever et al. [5] show that carefully chosen momentum, together with good initialization, is crucial for training deep networks. Books write momentum in slightly different but equivalent ways; the simulation uses exactly the form above.',
      ),
      TheorySection(
        "The experiment's function",
        'The simulation uses f(x) = x⁴/4 − x² + 0.3x, so the gradient is f′(x) = x³ − 2x + 0.3 and the curvature is f″(x) = 3x² − 2. Setting f′(x) = 0 gives three critical points:',
        table: TheoryTable([
          ['Critical point x', 'f(x)', 'f″(x)', 'Type'],
          ['−1.484', '−1.435', '4.61', 'Global minimum'],
          ['0.152', '0.023', '−1.93', 'Local maximum (hill between the valleys)'],
          ['1.332', '−0.588', '3.32', 'Local minimum (trap)'],
        ]),
      ),
      TheorySection(
        'Learning rate and stability',
        'Near a minimum the function looks like a parabola with curvature L = f″. Gradient descent is stable only if η < 2/L. At the global minimum L ≈ 4.61, so η < 0.43; at the local minimum L ≈ 3.32, so η < 0.60. Because f″ grows with x², a large η can also make the iterates grow without bound. Too small an η converges very slowly.',
        equation: 'η < 2 / L',
        equationCaption: 'Stability condition near a minimum',
      ),
    ],
    assumptions: [
      'The function is smooth, so f′ exists everywhere.',
      'Gradient descent finds a nearby critical point, not necessarily the global minimum. Where the run ends depends on the starting point and the learning rate.',
      'With a small η, a start to the right of the hill at x ≈ 0.152 leads to the local minimum, and a start to the left leads to the global minimum. A large η or momentum can carry the iterate across the hill.',
    ],
    applications: [
      'Training machine-learning models by minimizing a loss function (DL-2).',
      'Fitting curves and regression models; tuning parameters in engineering design.',
    ],
    workedExample: TheorySection(
      'Worked example',
      'Start at x₀ = 1 with η = 0.1 and no momentum. Then f′(1) = 1 − 2 + 0.3 = −0.7, so x₁ = 1 + 0.07 = 1.07. Next f′(1.07) ≈ −0.615, so x₂ ≈ 1.1315. The path moves right towards the local minimum at 1.332, so this run stalls in the local minimum rather than reaching the global one. Starting at x₀ = −0.5 with the same η ends at −1.484, the global minimum.',
    ),
    simLinks: [
      SimLink('Starting point', 'Which basin of attraction the run falls into'),
      SimLink('Learning rate', 'Step size η; stability limit 2/L; slow, good or divergent runs'),
      SimLink('Momentum', 'The velocity term β; faster movement and possible overshoot'),
      SimLink('Steps', 'Number of iterations allowed'),
      SimLink('Final x, f(x), gradient', 'How close the run is to a critical point (gradient near 0)'),
      SimLink('Converged / diverged / stalled', 'Reaching a minimum, blowing up, or stopping in the local minimum'),
    ],
    callouts: [
      Callout(
        CalloutKind.mistake,
        'Assuming that a gradient near zero means the global minimum has been found. It only means a critical point has been reached.',
      ),
      Callout(CalloutKind.tip, 'Run the same start point at three learning rates (small, moderate, large) and compare the paths.'),
      Callout(
        CalloutKind.takeaway,
        'Gradient descent follows the slope downhill. The learning rate controls stability, momentum controls inertia, and the start point decides which minimum you reach.',
      ),
    ],
    keyTerms: ['Derivative', 'Gradient', 'Critical point', 'Learning rate', 'Momentum', 'Basin of attraction'],
    glossary: {
      'Derivative': "f′(x) = lim (h→0) [f(x + h) − f(x)] / h, the slope of the curve. Positive means f rises as x increases.",
      'Gradient':
          '∇f = (∂f/∂x₁, …, ∂f/∂xₙ). It points in the direction of steepest increase, so −∇f is the direction of steepest decrease.',
      'Critical point': "A point where f′(x) = 0. f″ > 0 means a minimum, f″ < 0 a maximum.",
      'Learning rate': 'η, the step size in xₖ₊₁ = xₖ − η·f′(xₖ). Near a minimum with curvature L, the run is stable only if η < 2/L.',
      'Momentum': 'A velocity v that accumulates past gradients: vₖ₊₁ = β·vₖ − η·f′(xₖ), xₖ₊₁ = xₖ + vₖ₊₁. It speeds progress and damps oscillation but can overshoot.',
      'Basin of attraction':
          'The set of start points from which the run ends in a given minimum. Here the hill at x ≈ 0.152 separates the two basins.',
    },
    preTest: [
      Question(
        'A positive derivative f′(x) means…',
        ['f rises as x increases', 'f falls as x increases', 'x is a minimum', 'f(x) is zero'],
        0,
        'The derivative is the slope; positive slope means the function is increasing.',
      ),
      Question(
        'Gradient descent steps in the direction of…',
        ['−∇f, the steepest decrease', '+∇f, the steepest increase', 'the x-axis only', 'a random direction'],
        0,
        '∇f points uphill, so the update subtracts it.',
      ),
      Question(
        'At a critical point with f″(x) > 0 there is a…',
        ['minimum', 'maximum', 'discontinuity', 'root of f'],
        0,
        'Positive curvature means the curve bends upward: a minimum.',
      ),
    ],
    procedure: [
      ProcedureStep(
        'Set start x₀ = 1, η = 0.10 and β = 0, then press Step twice.',
        'x₁ = 1.0700 and x₂ ≈ 1.1315; the path heads right, as in the worked example.',
      ),
      ProcedureStep('Press ▶ Run.', 'The ball settles at x ≈ 1.332 and the status reads "Stalled in local minimum".'),
      ProcedureStep('Set x₀ = −0.5 (same η) and run again.', 'The run ends at x ≈ −1.484: "Converged to global minimum".'),
      ProcedureStep(
        'From x₀ = 1, try η = 0.02, 0.30 and 0.70.',
        '0.02 is slow, 0.30 converges in a few steps, and 0.70 (above 2/L ≈ 0.60) keeps bouncing between two points: "Oscillating".',
      ),
      ProcedureStep(
        'Set x₀ = 2.4 and η = 0.60, then run.',
        'The first step overshoots far to the left and the iterates blow up: "Diverged".',
      ),
      ProcedureStep(
        'Set x₀ = 2, η = 0.10 and run with β = 0, then with β = 0.9.',
        'Without momentum the run stalls at 1.332; with β = 0.9 the velocity carries it over the hill to −1.484.',
      ),
    ],
    postTest: [
      Question('From x₀ = 1 with η = 0.1, f′(1) = −0.7. What is x₁?', ['1.07', '0.93', '1.7', '0.3'], 0, 'x₁ = 1 − 0.1 · (−0.7) = 1.07.'),
      Question(
        'At the global minimum x ≈ −1.484, f″ ≈ 4.61. Gradient descent there is stable only if…',
        ['η < 0.43', 'η < 4.61', 'η > 0.43', 'any η works'],
        0,
        'Stability requires η < 2/L = 2/4.61 ≈ 0.43.',
      ),
      Question(
        'With a small η and no momentum, a run starting at x₀ = 1 ends at…',
        ['the local minimum x ≈ 1.332', 'the global minimum x ≈ −1.484', 'the hill x ≈ 0.152', 'infinity'],
        0,
        'x₀ = 1 lies right of the hill, inside the basin of the local minimum.',
      ),
      Question(
        'Momentum with β = 0 is the same as…',
        ['plain gradient descent', 'Adam', "Newton's method", 'bisection'],
        0,
        'With β = 0 the velocity is just −η·f′(x), the plain gradient descent step.',
      ),
      Question(
        'A gradient near zero at the end of a run means…',
        [
          'a critical point was reached, not necessarily the global minimum',
          'the global minimum was found',
          'the run diverged',
          'the learning rate was too large',
        ],
        0,
        'f′ = 0 at every critical point, including local minima and maxima.',
      ),
    ],
    references: [_r3, _r4, _r5, _r6],
  ),

  Experiment(
    id: 104,
    code: 'MA-4',
    slug: 'eigenvectors',
    shortName: 'Eigenvectors',
    title: 'Eigenvalues and Eigenvectors',
    tagline: 'Find the directions a matrix leaves unturned',
    level: 'Intermediate',
    topic: 'Math',
    icon: Icons.open_in_full_rounded,
    gradient: [Color(0xFFFFA726), Color(0xFFE65100)],
    aim: 'Search for the directions a matrix only stretches, read off their eigenvalues, and connect symmetric matrices to the principal axes used by PCA.',
    outcomes: [
      'Define an eigenvector and an eigenvalue and recognise them geometrically',
      'Find eigenvalues of a 2x2 matrix from the characteristic equation',
      'Explain why symmetric matrices have perpendicular eigenvectors',
      'Connect eigen-decomposition to the principal axes used by PCA',
    ],
    prerequisites: ['MA-1 · Linear Algebra Visualizer'],
    unlocks: ['ML-3'],
    theory: [
      TheorySection(
        'Definition',
        'Most vectors change direction when a matrix acts on them. An eigenvector is a special direction that is only stretched or flipped, not turned. The eigenvalue tells how much. If λ > 1 the vector is stretched, if 0 < λ < 1 it is shrunk, if λ < 0 it is flipped, and if λ = 0 it is collapsed to the origin.',
        equation: 'A v = λ v,    v ≠ 0',
        equationCaption: 'v = eigenvector (direction), λ = eigenvalue (stretch factor)',
      ),
      TheorySection(
        'Finding eigenvalues',
        'A nonzero solution of (A − λI)v = 0 exists only when det(A − λI) = 0. For a 2x2 matrix this is the characteristic equation, which uses the trace and determinant from MA-1:',
        equation: 'λ² − (tr A)·λ + det A = 0\nλ = [ tr A ± √( (tr A)² − 4·det A ) ] / 2\nλ₁ + λ₂ = tr A,     λ₁ · λ₂ = det A',
        equationCaption: 'Characteristic equation',
        after: 'Once λ is known, the eigenvector comes from solving (A − λI)v = 0.',
      ),
      TheorySection(
        'Special cases',
        'Some matrices behave differently:',
        bullets: [
          'Rotation matrices (except 0° and 180°) have complex eigenvalues. No real direction stays fixed, so the test vector in the simulation never lines up.',
          'A shear such as [1 1; 0 1] has the repeated eigenvalue 1 and only one eigenvector direction.',
          'Symmetric matrices (A = Aᵀ) always have real eigenvalues and perpendicular eigenvectors. They can be written A = QΛQᵀ, with the eigenvectors in the columns of Q and the eigenvalues on the diagonal of Λ (the spectral theorem).',
        ],
      ),
      TheorySection(
        'Why this matters for PCA',
        'The covariance matrix of a data set is symmetric. Its eigenvectors are the principal component directions and its eigenvalues are the variances along them. Jolliffe and Cadima [7] state that finding the principal components reduces to an eigenvalue and eigenvector problem.',
        equation: 'Σ v = λ v\nexplained variance ratio of PC1 = λ₁ / (λ₁ + λ₂)',
        equationCaption: 'PCA as an eigenproblem',
      ),
      TheorySection(
        'Finding the dominant eigenvector by repeated multiplication',
        'Multiplying any starting vector again and again by A (and rescaling it) turns it towards the eigenvector with the largest |λ|. This power iteration idea is used in link analysis: Brin and Page [8] describe PageRank as corresponding to the principal eigenvector of the normalized link matrix of the web.',
        equation: 'v ← A v / ‖A v‖',
        equationCaption: 'Power iteration',
      ),
    ],
    assumptions: [
      'The experiment uses real 2x2 matrices. Complex eigenvalues are only reported, not drawn as directions.',
      'Eigenvectors are defined up to scale and sign, so (1, 1) and (−2, −2) describe the same direction.',
    ],
    applications: [
      'PCA and dimensionality reduction (ML-3).',
      'Ranking web pages and networks (PageRank).',
      'Stability analysis of systems and understanding of how repeated matrix multiplication behaves, which matters for deep networks (DL-5, DL-6).',
    ],
    workedExample: TheorySection(
      'Worked example',
      'Let A = [2 1; 1 2]. Then tr A = 4 and det A = 3, so λ² − 4λ + 3 = 0 and λ = 3 or λ = 1. For λ = 3 the eigenvector is (1, 1), because A(1, 1) = (3, 3). For λ = 1 the eigenvector is (1, −1), because A(1, −1) = (1, −1). The matrix is symmetric, and the two eigenvectors are perpendicular.',
      after: 'In the simulation, rotating the test vector to 45° makes its image line up with it and the ratio |Av| / |v| reads 3.',
    ),
    simLinks: [
      SimLink('Rotate the test vector', 'Search for a direction with Av parallel to v'),
      SimLink('Image of the test vector under A', 'Av compared with v'),
      SimLink('Highlight when aligned', 'An eigenvector has been found'),
      SimLink('Ratio of lengths (with sign)', 'The eigenvalue λ'),
      SimLink('Symmetric-matrix mode', 'Perpendicular eigenvectors; the PCA axes preview'),
    ],
    callouts: [
      Callout(
        CalloutKind.mistake,
        'Expecting every matrix to have real eigenvectors. A pure rotation has none, so no alignment will be found.',
      ),
      Callout(CalloutKind.tip, 'Use the check tr A = λ₁ + λ₂ and det A = λ₁λ₂ to confirm eigenvalues you have found.'),
      Callout(
        CalloutKind.takeaway,
        'Eigenvectors are the directions a matrix leaves unturned; eigenvalues are the stretch along them. For covariance matrices, they give the axes and the spread that PCA uses.',
      ),
    ],
    keyTerms: ['Eigenvector', 'Eigenvalue', 'Characteristic equation', 'Symmetric matrix', 'Spectral theorem', 'Power iteration'],
    glossary: {
      'Eigenvector': 'A nonzero vector v that A only stretches or flips: Av = λv. Defined up to scale and sign.',
      'Eigenvalue': 'The factor λ in Av = λv. λ > 1 stretches, 0 < λ < 1 shrinks, λ < 0 flips, λ = 0 collapses.',
      'Characteristic equation': 'det(A − λI) = 0; for a 2x2 matrix, λ² − (tr A)·λ + det A = 0.',
      'Symmetric matrix':
          'A matrix with A = Aᵀ. It always has real eigenvalues and perpendicular eigenvectors; covariance matrices are symmetric.',
      'Spectral theorem':
          'A symmetric matrix can be written A = QΛQᵀ, with eigenvectors in the columns of Q and eigenvalues on the diagonal of Λ.',
      'Power iteration': 'Repeatedly computing v ← Av / ‖Av‖. The vector turns towards the eigenvector with the largest |λ|; PageRank is built on this idea.',
    },
    preTest: [
      Question(
        'An eigenvector of A is a nonzero vector v that…',
        ['A only stretches or flips: Av = λv', 'A rotates by 90°', 'A always sends to zero', 'is perpendicular to Av'],
        0,
        'An eigenvector keeps its direction (up to sign) under A.',
      ),
      Question(
        'For a 2x2 matrix, λ₁ + λ₂ equals…',
        ['tr A', 'det A', '1', 'a·d'],
        0,
        'The sum of the eigenvalues equals the trace; their product equals the determinant.',
      ),
      Question(
        'A pure 90° rotation of the plane has…',
        ['no real eigenvectors', 'two perpendicular real eigenvectors', 'eigenvalue 0', 'eigenvalue 90'],
        0,
        'Every direction is turned, so no real direction stays fixed; the eigenvalues are complex.',
      ),
    ],
    procedure: [
      ProcedureStep(
        'With A = [2 1; 1 2], drag the white test vector (or use the angle slider) slowly around the circle.',
        'Av (amber) usually points in a different direction from v; the turn-angle strip shows by how much.',
      ),
      ProcedureStep('Stop at 45°.', 'v and Av line up, the panel turns green and the ratio reads λ = 3.00.'),
      ProcedureStep('Now go to 135°.', 'They align again with λ = 1.00. This direction is perpendicular to the first one.'),
      ProcedureStep(
        'Set any angle and press "Power step" several times.',
        'v swings towards 45° (or 225°), the dominant eigenvector with |λ| = 3.',
      ),
      ProcedureStep(
        'Tap the "Rotate 90°" preset and sweep the angle.',
        'Nothing ever aligns and the eigenvalues are reported as complex (0 ± 1i).',
      ),
      ProcedureStep('Tap "Shear" and sweep.', 'Only the x-axis direction aligns: the repeated eigenvalue 1 with a single eigenvector.'),
      ProcedureStep(
        'Turn on Symmetric mode and move the b slider.',
        'c follows b, the eigenvalues stay real and the two eigenvectors stay perpendicular.',
      ),
    ],
    postTest: [
      Question(
        'What are the eigenvalues of A = [2 1; 1 2]?',
        ['3 and 1', '2 and 2', '4 and 3', '1 and −1'],
        0,
        'tr A = 4 and det A = 3, so λ² − 4λ + 3 = 0, giving λ = 3 or 1.',
      ),
      Question(
        'For λ = 3 of A = [2 1; 1 2], an eigenvector is…',
        ['(1, 1)', '(1, −1)', '(1, 0)', '(0, 1)'],
        0,
        'A(1, 1) = (3, 3) = 3·(1, 1).',
      ),
      Question(
        'Symmetric matrices always have…',
        ['real eigenvalues and perpendicular eigenvectors', 'complex eigenvalues', 'only one eigenvector direction', 'zero determinant'],
        0,
        'This is the spectral theorem: A = QΛQᵀ.',
      ),
      Question(
        'In PCA, the eigenvectors of the covariance matrix give…',
        ['the principal component directions', 'the mean of the data', 'the number of clusters', 'the learning rate'],
        0,
        'Their eigenvalues are the variances along those directions.',
      ),
      Question(
        'A covariance matrix has eigenvalues 3 and 1. What share of the variance does PC1 explain?',
        ['75%', '25%', '33%', '100%'],
        0,
        'λ₁ / (λ₁ + λ₂) = 3 / 4 = 75%.',
      ),
    ],
    references: [_r7, _r8, _r14],
  ),

  Experiment(
    id: 105,
    code: 'MA-5',
    slug: 'optimization',
    shortName: 'Optimization',
    title: 'Convex and Non-Convex Optimization',
    tagline: 'Race GD, momentum and Adam across loss surfaces',
    level: 'Advanced',
    topic: 'Math',
    icon: Icons.terrain_rounded,
    gradient: [Color(0xFFEF5350), Color(0xFFB71C1C)],
    aim: 'Compare gradient descent, momentum and Adam on convex, saddle, ill-conditioned and many-minima surfaces, and use the Hessian to explain what each optimizer runs into.',
    outcomes: [
      'Define convexity and explain why convex problems are easier',
      'Classify a critical point as minimum, maximum or saddle using the Hessian',
      'Explain why narrow valleys and saddle points slow down gradient descent',
      'Compare gradient descent, momentum and Adam on different surfaces',
    ],
    prerequisites: ['MA-3 · Calculus and Gradient Descent'],
    unlocks: ['DL-3', 'AI-4'],
    theory: [
      TheorySection(
        'Convex functions',
        'A function is convex if the straight line between any two points on its graph stays on or above the graph [12].',
        equation: 'f( θx + (1 − θ)y ) ≤ θ f(x) + (1 − θ) f(y),   0 ≤ θ ≤ 1\ntwice differentiable:  convex ⇔ Hessian H is positive semidefinite everywhere',
        equationCaption: 'Convexity',
        after: 'For a convex function every local minimum is a global minimum, and a strictly convex function has exactly one. This is why gradient descent is reliable on a convex "bowl", and why logistic regression and linear regression are well behaved.',
      ),
      TheorySection(
        'Classifying critical points with the Hessian',
        'At a critical point (∇f = 0), look at the eigenvalues of the Hessian H, the matrix of second derivatives. This uses the eigenvalue theory from MA-4.',
        table: TheoryTable([
          ['Eigenvalues of H', 'Point type', 'Example'],
          ['All positive', 'Local minimum', 'Bowl: f = x² + y²'],
          ['All negative', 'Local maximum', 'Hill: f = −x² − y²'],
          ['Mixed signs', 'Saddle point', 'Saddle: f = x² − y²'],
        ]),
      ),
      TheorySection(
        'Conditioning and narrow valleys',
        'The condition number κ = λmax / λmin of the Hessian measures how stretched the contours are. For a quadratic with the best fixed step, gradient descent shrinks the error by about (κ − 1)/(κ + 1) per step, so large κ means slow zig-zag progress.',
        equation: 'f(x, y) = (1 − x)² + 100(y − x²)²\nH(1, 1) = [ 802  −400 ; −400  200 ],  λ ≈ 1001.6 and 0.40,  κ ≈ 2500',
        equationCaption: 'Rosenbrock function',
        after: 'The Rosenbrock function has a global minimum at (1, 1) inside a narrow curved valley.',
      ),
      TheorySection(
        'Non-convex landscapes and saddle points',
        'Functions with many minima (for example the Rastrigin function) have many traps, and the end point depends on the start. In high dimensions, Dauphin et al. [9] argue that saddle points, not local minima, are the main obstacle to rapid optimization, because they are surrounded by plateaus that slow learning and can look like a minimum. Li et al. [11] use visualization to show how architecture and training choices change the shape of neural loss surfaces and the minimizers found.',
      ),
      TheorySection(
        'Optimizers compared',
        'Each optimizer uses the gradient g at the current point; t is the step number.',
        equation: 'Gradient descent:  θ ← θ − η g\nMomentum:  v ← βv − ηg ;  θ ← θ + v\nAdam:  m ← β₁m + (1 − β₁)g ;  s ← β₂s + (1 − β₂)g²\n       m̂ = m/(1 − β₁ᵗ) ;  ŝ = s/(1 − β₂ᵗ) ;  θ ← θ − α m̂ / (√ŝ + ε)',
        equationCaption: 'Update rules',
        after: 'Adam [10] keeps running estimates of the gradient (first moment) and its square (second moment) and gives each parameter its own step size. Its authors report default values α = 0.001, β₁ = 0.9, β₂ = 0.999, ε = 10⁻⁸. Ruder [4] explains the motivation for momentum and adaptive methods. Their convergence guarantee is given for convex problems, so on non-convex surfaces none of the optimizers is guaranteed to reach the global minimum.',
      ),
      TheorySection(
        'Typical behaviour on each surface',
        'The table gives typical behaviour. The exact paths in the simulation depend on the step size and the start point, so use it to test each statement.',
        table: TheoryTable([
          ['Surface', 'Gradient descent', 'Momentum / Adam'],
          ['Bowl (convex)', 'Reaches the single minimum', 'Reach it too; may overshoot slightly'],
          [
            'Saddle',
            'Slows near the saddle; may pass through if the start has a downhill component',
            'Often escape sooner because velocity or per-parameter steps build up',
          ],
          ['Rosenbrock', 'Zig-zags in the valley, very slow', 'Usually faster along the valley'],
          ['Many minima', 'Ends in the nearest basin', 'Can cross shallow basins, but no guarantee'],
        ]),
      ),
    ],
    assumptions: [
      'The experiment works on 2D functions so the paths can be drawn on contour plots. Real neural-network landscapes have millions of dimensions.',
      'Starting from several points shows basins of attraction but does not prove that the global minimum was found.',
      'Optimizer settings are chosen for display, not tuned for best performance.',
    ],
    applications: [
      'Training neural networks (DL-3, DL-4) and choosing optimizers and learning rates.',
      'Global search methods such as the genetic algorithm (AI-4) that do not use gradients and are used when the landscape is rugged.',
    ],
    workedExample: TheorySection(
      'Worked example',
      'For f(x, y) = x² − y², the gradient is (2x, −2y), so the only critical point is the origin. The Hessian is diag(2, −2), with mixed signs, so the origin is a saddle. Starting exactly on the x-axis, gradient descent slides to the origin and stays; starting with any y ≠ 0, the iterate moves away along the y-direction. On the bowl f = x² + y² every start converges to the origin.',
    ),
    simLinks: [
      SimLink('Function choice (bowl, saddle, Rosenbrock, many minima)', 'Convex, saddle, ill-conditioned and non-convex landscapes'),
      SimLink('Several starting points', 'Basins of attraction and dependence on the start'),
      SimLink('Optimizer (gradient descent, momentum, Adam)', 'Update rules in section 5'),
      SimLink('Contour plot with paths', 'How each optimizer moves across the surface'),
      SimLink('Loss vs iteration', 'Speed and stability of convergence'),
    ],
    callouts: [
      Callout(
        CalloutKind.mistake,
        'Believing that the most advanced optimizer always wins. On some surfaces plain gradient descent with a good step size is just as effective, and none guarantees the global minimum on non-convex problems.',
      ),
      Callout(CalloutKind.tip, 'Run the same function from five different starting points before judging an optimizer.'),
      Callout(
        CalloutKind.takeaway,
        'Convexity guarantees that a local minimum is global. Without it, the start point, the shape of the surface and the optimizer all decide where you end up.',
      ),
    ],
    keyTerms: ['Convex function', 'Hessian', 'Saddle point', 'Condition number', 'Adam', 'Basin of attraction'],
    glossary: {
      'Convex function': 'The line between any two points of the graph stays on or above it. Every local minimum is then a global minimum.',
      'Hessian': 'The matrix of second derivatives. At a critical point its eigenvalues classify it: all positive = minimum, all negative = maximum, mixed = saddle.',
      'Saddle point':
          'A critical point that is a minimum along some directions and a maximum along others, e.g. the origin of f = x² − y².',
      'Condition number':
          'κ = λmax / λmin of the Hessian. Large κ means stretched contours and slow zig-zag progress; Rosenbrock has κ ≈ 2500 at (1, 1).',
      'Adam': 'An optimizer that keeps running averages of g and g², bias-corrects them and gives each parameter its own step size. Defaults α = 0.001, β₁ = 0.9, β₂ = 0.999, ε = 10⁻⁸.',
      'Basin of attraction': 'The region of start points that end in the same minimum.',
    },
    preTest: [
      Question(
        'A function is convex when…',
        [
          'the line between any two points of its graph stays on or above the graph',
          'its graph has many valleys',
          'its gradient is zero everywhere',
          'it is always positive',
        ],
        0,
        'This is the definition of convexity used by Boyd and Vandenberghe.',
      ),
      Question(
        'For a convex function, every local minimum is…',
        ['a global minimum', 'a saddle point', 'a local maximum', 'unreachable by gradient descent'],
        0,
        'That is why gradient descent is reliable on a convex bowl.',
      ),
      Question(
        'At a critical point the Hessian has eigenvalues 2 and −2. The point is a…',
        ['saddle point', 'local minimum', 'local maximum', 'global minimum'],
        0,
        'Mixed signs mean a saddle, as for f = x² − y² at the origin.',
      ),
    ],
    procedure: [
      ProcedureStep(
        'Choose Bowl and press ▶ Run.',
        'All three optimizers reach the single minimum at the origin; momentum and Adam overshoot slightly.',
      ),
      ProcedureStep(
        'Choose Saddle (the start sits just off the x-axis) and run.',
        'Gradient descent slows near the origin, then drifts away along y; momentum and Adam leave sooner. Paths that leave the plot are marked "escaped".',
      ),
      ProcedureStep(
        'Choose Rosenbrock and run until the step counter stops.',
        'Gradient descent creeps along the curved valley; momentum and Adam get much closer to (1, 1).',
      ),
      ProcedureStep(
        'Choose Many minima, press "5 random starts" and run.',
        'Different starts end in different basins; most do not reach the global minimum at (0, 0).',
      ),
      ProcedureStep('Tap the contour plot to add your own start points (up to 5).', 'Each start gets its own set of paths.'),
      ProcedureStep(
        'Compare the loss-vs-iteration chart.',
        'It shows how fast and how smoothly each optimizer lowers f for the first start point.',
      ),
    ],
    postTest: [
      Question(
        "Rosenbrock's Hessian at (1, 1) has eigenvalues ≈ 1001.6 and 0.40. Its condition number κ is about…",
        ['2500', '1000', '0.4', '1'],
        0,
        'κ = λmax / λmin ≈ 1001.6 / 0.40 ≈ 2500.',
      ),
      Question(
        'A large condition number makes gradient descent…',
        ['zig-zag slowly along the narrow valley', 'converge in one step', 'always diverge', 'skip the minimum entirely'],
        0,
        'Error shrinks only by about (κ − 1)/(κ + 1) per step.',
      ),
      Question(
        'Dauphin et al. argue that in high dimensions the main obstacle to fast optimization is…',
        ['saddle points surrounded by plateaus', 'local maxima', 'convex bowls', 'too few parameters'],
        0,
        'Plateaus around saddles slow learning and can look like a minimum.',
      ),
      Question(
        "Adam's reported default values are…",
        [
          'α = 0.001, β₁ = 0.9, β₂ = 0.999, ε = 10⁻⁸',
          'α = 0.1, β₁ = 0.5, β₂ = 0.5, ε = 1',
          'α = 1, β₁ = 0, β₂ = 0, ε = 0',
          'α = 0.01, β₁ = 0.999, β₂ = 0.9, ε = 10⁻³',
        ],
        0,
        'These defaults come from Kingma and Ba (2015).',
      ),
      Question(
        'On f = x² − y², gradient descent started exactly on the x-axis…',
        ['slides to the origin and stays there', 'escapes along y immediately', 'diverges along x', 'never moves'],
        0,
        'On the x-axis the y-gradient is zero, so the iterate never gains a y-component.',
      ),
    ],
    references: [_r4, _r9, _r10, _r11, _r12],
  ),
];
