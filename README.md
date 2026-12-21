# ICARUS UAV Mass Budget

MATLAB script for estimating installed aircraft mass and tracking component uncertainty bounds, developed for ICARUS Fly Team.

## Run

Open `uav_mass_budget.m` in MATLAB and click **Run**. Enter the nozzle, chamber and solid-fuel masses in grams, or press Enter to accept the suggested values. Enter each uncertainty in grams or percent (for example `10` or `5%`); a blank uncertainty remains unknown.

Update `otherParts` with measured or documented component masses, quantities, uncertainties and sources. Set `structurePct` to the lower, nominal and upper structural shares of complete takeoff mass, and provide `structureSource`.

## Outputs and assumptions

- Prints the known component subtotal and lists missing inputs.
- Computes total takeoff mass only when required component data and the nominal structural share are available.
- Displays component masses and stated bounds in a horizontal chart. Open circles indicate unknown uncertainty.
- Uses `NaN` for unknown data; unknown uncertainty is not treated as zero.
- Uses total mass = component subtotal / (1 - structural share).
- Bounds are deterministic input tolerances, not statistical confidence intervals.

This version estimates mass, not center of gravity: it does not include component position inputs. Several component masses and structural shares remain pending, so the default run does not produce a complete aircraft total.

## Requirements

MATLAB with support for local functions in scripts and horizontal error bars. The optional figure export command uses `exportgraphics`. No additional toolbox is explicitly used.

The uploaded script is preserved without changes to its calculations or input data. It has not been execution-tested in MATLAB as part of this upload.
