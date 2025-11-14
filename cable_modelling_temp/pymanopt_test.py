import autograd.numpy as np
from pymanopt import Problem
from pymanopt.manifolds import SpecialOrthogonalGroup, Euclidean, Product
from pymanopt.optimizers import SteepestDescent
from pymanopt.function import autograd

# --- Known data ---
L = 2.421  # rod length (m)

# World anchor points (replace with your actual values)
W = np.array([
    [0.1, 0.0, 3.0],
    [-0.05, 0.0866, 3.0],
    [-0.05, -0.0866, 3.0]
])

# Object attachment points in object frame (replace with your actual values)
O = np.array([
    [0.1, 0.0, 0.03],
    [-0.05, 0.0866, 0.03],
    [-0.05, -0.0866, 0.03]
])

# Initial guess
R0 = np.eye(3)        # identity rotation
t0 = np.zeros(3)      # zero translation
x0 = (R0, t0)

# --- Manifold: SO(3) × ℝ³ ---
manifold = Product([SpecialOrthogonalGroup(3), Euclidean(3)])

# --- Cost function ---
@autograd(manifold)
def cost(R, t): #X
    #R, t = X  # R ∈ SO(3), t ∈ ℝ³
    residuals = []
    for i in range(3):
        pred = R @ O[i] + t
        residuals.append(np.linalg.norm(W[i] - pred) - L)
    return 0.5 * np.sum(np.square(residuals))

# --- Define and solve problem ---
problem = Problem(manifold=manifold, cost=cost)
solver = SteepestDescent() #maxiter=500
result = solver.run(problem, initial_point=x0)

print("\nOptimized rotation:\n", result.point[0])
print("Optimized translation:\n", result.point[1])
