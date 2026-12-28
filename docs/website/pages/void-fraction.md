---
title: Void fraction
class: TRANSFORM.Fluid.ClosureRelations.VoidFraction.Homogeneous_wSlipVelocity
kind: correlation
summary: The void fraction is the share of the cross section of a pipe that vapor fills. This model calculates it from the steam quality, the densities of liquid and vapor, and the ratio of their velocities. The flow models of pipes use it for the density of a boiling mixture.
limit: You have to give the ratio of the velocities. With the default, equal velocities, the void fraction in upward flow often comes out too high. Vapor below boiling comes only from functions that you call yourself.
scope:
  code: Slip ratio 1 to 4, quality 0.02 to 0.32
  validation: Seven heated tubes, 3.0 to 14.7 MPa
adverse:
  validation: The pipe model has no steam below boiling, where up to 0.36 was measured
not_applicable:
  calculation: The model evaluates a formula. Nothing is divided in space or time.
checks:
- kind: code
  what: "Void fraction of water at 2 m/s and steam at 2 to 8 m/s, quality 0.02 to 0.32, densities of 7 MPa"
  reference: Flow areas that the two mass flows need, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.VoidFraction_SlipRatio
  vars: ["unitTests.x[2]"]
  page: pipe-flow-models
- kind: code
  what: "The same at equal velocities, by the function"
  reference: Flow areas that the two mass flows need, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.VoidFraction_SlipRatio
  vars: ["unitTests.x[3]"]
  page: pipe-flow-models
- kind: code
  what: "The same: slip ratio"
  reference: Ratio of the velocities
  test: TRANSFORMTest.Fluid.ClosureRelations.VoidFraction_SlipRatio
  vars: ["unitTests.x[1]"]
  page: pipe-flow-models
- kind: code
  what: "Steam share at four heights in each of six heated tubes, 3.0 to 14.7 MPa, slip ratio 1"
  reference: Heat balance and water properties, by hand
  test: TRANSFORMTest.Experiments.SubcooledBoiling_SteamShare
  vars: [p30.alpha, p44.alpha, p68.alpha, p147.alpha, q044.alpha, q170.alpha]
  unit: "%"
  scale: 100
  page: experiments/subcooled-boiling
- kind: validation
  what: "Void fraction along seven evenly heated tubes with water at about 1000 kg/(m²·s), 3.0 to 14.7 MPa: `alphaV_Homogeneous_wSlipRatio` at slip ratio 1, with the enthalpy that the pipe model gives"
  reference: Measured void fraction, good to 0.04 [Bartolomei1982]
  test: TRANSFORMTest.Experiments.SubcooledBoiling_SteamShare
  result: "Average enthalpy below boiling: 0 where up to 0.36 was measured. Quality 0 to 0.03: up to 0.26 too low. Above: 0.08 root mean square, 0.17 at most."
  page: experiments/subcooled-boiling
- kind: validation
  what: "The same seven tubes: `x_SubcooledBoiling` and `alphaV_DriftFlux` with the enthalpy of the pipe model"
  reference: Measured void fraction, good to 0.04 [Bartolomei1982]
  test: TRANSFORMTest.Experiments.SubcooledBoiling_SteamShare
  result: "Below boiling 0.08 root mean square, above a quality of 0.03 0.04. At 3.0 MPa up to 0.20 too high, in the other six tubes at most 0.11 off."
  page: experiments/subcooled-boiling
- kind: code
  what: "`x_SubcooledBoiling` at 200 and 1500 kg/(m²·s) and with a cooled wall, quality −0.2 to 1.1"
  reference: The equations written out outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.VoidFraction_SubcooledBoiling
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  unit: " "
  page: experiments/subcooled-boiling
- kind: code
  what: "`alphaV_DriftFlux` for these qualities, for a flow from rest, and without drift"
  reference: The equations written out outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.VoidFraction_SubcooledBoiling
  vars: ["unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  unit: " "
  page: experiments/subcooled-boiling
- kind: code
  what: "Mass and energy held in a pipe with boiling water at 70 bar, slip ratio 2 and 1 to 1.8, `use_slipMass = true`"
  reference: Energy balance of each volume and saturated water of IAPWS-IF97, by hand
  test: TRANSFORMTest.Fluid.Pipes.SlipRatio_HeldMass
  result: "3.907 kg and 5.046 MJ at slip ratio 2, 3.787 kg at 1.8, within 0.01 %"
  page: pipe-energy-work
not_covered: |
  - A slip ratio that you give yourself against a measurement.
  - Vapor below boiling at mass fluxes other than about 1000 kg/(m²·s), other diameters than 12 mm and uneven heating.
  - Downward and horizontal flow, and flow without heating.
  - Fluids other than water.
references:
- {key: Bartolomei1982, text: "F. J. Collado, C. Monné, A. Pascau. *A New Heat Balance for Flow Boiling.* University of Zaragoza. Measurements of G. G. Bartolomei and others, Thermal Engineering 29, 132-135, 1982."}
- {key: Saha1974, text: "P. Saha, N. Zuber. Point of net vapor generation and vapor void fraction in subcooled boiling. Proc. 5th Int. Heat Transfer Conf., Tokyo, vol. 4, 175-179, 1974."}
- {key: Levy1967, text: "S. Levy. Forced convection subcooled boiling: prediction of vapor volumetric fraction. Int. J. Heat Mass Transfer 10, 951-965, 1967."}
- {key: Zuber1965, text: "N. Zuber, J. A. Findlay. Average volumetric concentration in two-phase flow systems. J. Heat Transfer 87, 453-468, 1965."}
---
## Choosing

| Case | Class |
| --- | --- |
| Void fraction in a pipe model | `Homogeneous_wSlipVelocity`, the default of the two-phase flow models |
| The same formula in an equation of your own | `alphaV_Homogeneous_wSlipRatio` |
| The slip ratio from two known velocities | `S_simpleVelocity` |
| Void fraction along a heated wall, also below boiling | `x_SubcooledBoiling`, then `alphaV_DriftFlux`, called in your own model |
| Mass and energy that a volume holds with slip | `HeldFluid`. Pipes contain it and turn it on with `use_slipMass` |

## Equations

$$\alpha = \frac{\rho_l\, x}{S\, \rho_v\, (1 - x) + \rho_l\, x}, \qquad S = \frac{v_v}{v_l}$$

$\alpha$ is the void fraction and $x$ the quality, the share of the vapor in the mass flow rate. $\rho_l$ and $\rho_v$ are the densities of liquid and vapor, $v_l$ and $v_v$ their real velocities, each in the area that the phase fills, and $S$ is the slip ratio (`S`). With $S = 1$ this is the homogeneous model.

The equation follows from the areas that the two mass flows need, $\dot m_l/(\rho_l v_l)$ and $\dot m_v/(\rho_v v_v)$. The density of the mixture is then

$$\rho = \alpha\, \rho_v + (1 - \alpha)\, \rho_l$$

**Vapor below boiling.** At a hot wall bubbles form before the liquid as a whole boils. `x_SubcooledBoiling` gives the quality with this vapor from the thermodynamic quality $x_{th}$, which is negative below boiling [Saha1974] [Levy1967]:

$$x = \frac{x_{th} - f}{1 - f}, \qquad f = x_o\, e^{x_{th}/x_o - 1}, \qquad x_o = -\frac{q}{h_{lv}} \min\left(0.0022\,\frac{D\, c_{p,l}}{\lambda_l},\ \frac{153.8}{G}\right)$$

$q$ is the heat flux at the heated wall, $G$ the mass flux, $D$ the hydraulic diameter and $h_{lv}$ the heat of evaporation. Below $x_o$ there is no vapor.

**Drift flux.** `alphaV_DriftFlux` gives the void fraction of an upward flow without a slip ratio [Zuber1965]:

$$\alpha = \frac{x\, G}{C_0 \left[x + (1 - x)\rho_v/\rho_l\right] G + \rho_v v_d}, \qquad v_d = 1.53 \left[\frac{\sigma g (\rho_l - \rho_v)}{\rho_l^2}\right]^{1/4}, \qquad C_0 = 1.2$$

In the classes the liquid is called the primary phase (`p`) and the vapor the secondary phase (`s`).

## Assumptions and limits

| Quantity | Range | Outside |
| --- | --- | --- |
| Quality $x$ | 0 to 1. Pipes limit it themselves. | The result has no meaning, without a message |
| Slip ratio `S` | Above 0; above 1 where the vapor is faster | 0 or a negative value gives a wrong result or stops the run |
| Void fraction from `alphaV_DriftFlux` | Bubbly flow, upward. For slug flow give `v_drift` $= 0.35\sqrt{g (\rho_l - \rho_v) D/\rho_l}$ | At a quality of 1 it gives about 0.83 instead of 1, and with the flow at rest 0, without a message |
| Liquid velocity in `S_simpleVelocity` | Above 0 | The run stops with a message |

- **No formula for the slip.** `S` does not follow from pressure, flow or direction by itself.
- **No vapor in subcooled liquid in the pipe models.** The functions for it do not act on the density, the pressure loss or the heat transfer of a pipe.
- **`x_SubcooledBoiling`** is for steady flow along a heated wall. Vapor that reaches colder liquid or an unheated part does not condense. The onset comes from measurements at 0.1 to 13.8 MPa in channels of 4 to 13 mm.
- **Mass in the pipe.** In a pipe, `S` acts on static head and friction. The volumes hold the mass that goes with it only with `use_slipMass = true`. Without it a warning appears, and at 70 bar with `S = 2` the mass is 14, 24 and 31 % too small for a quality of 0.02, 0.05 and 0.10.
- **Slip ratio that depends on the mass flow rate.** With `use_slipMass = true` such a model can fail to translate.

## Use

{{figure void-fraction | Void fraction of water and steam. The figure uses the equation of the model with densities from the library.}}

- **At low pressure** the void fraction rises steeply with the quality. The slip ratio matters most where both phases fill a large part of the pipe.
- **`S_simpleVelocity`** needs the real velocities, not the superficial ones that are based on the whole cross section.
- **In a pipe,** set the slip ratio inside the flow model and `use_slipMass = true` in the pipe, as in the example below. A `GenericDistributed_HX` has `use_slipMass_shell` and `use_slipMass_tube`. A pipe takes $x$ from the enthalpy of each volume.
- **Slip ratio that depends on the state.** Extend the model and give an equation for `S`. The inputs `rho_p`, `rho_s` and `x_abs` are at hand:

```
model SlipFromDensities
  extends TRANSFORM.Fluid.ClosureRelations.VoidFraction.Homogeneous_wSlipVelocity(
    S=(rho_p/rho_s)^(1/6));
end SlipFromDensities;
```

This equation is only an example. Used with `x_SubcooledBoiling` for the seven tubes it is as close as `alphaV_DriftFlux`, 0.06 against 0.07 root mean square, but its exponent was chosen with these tubes. Without the vapor below boiling it has not been compared.

- **Void fraction at a heated wall.** Call the two functions with the state of a volume. For water at 6.84 MPa, 961 kg/(m²·s) and 1.13 MW/m² in a tube of 12 mm, at a thermodynamic quality of −0.01:

{{code void-fraction-wall.mo}}

The void fraction is 0.341. In equilibrium it is 0.

## Example

Water and steam at 70 bar with a quality of 0.10 rise 10 m through a pipe of 100 mm. The steam is twice as fast as the water.

{{code void-fraction.mo}}

The void fraction is 0.531 and the pressure drop 36.1 kPa, nearly all of it static head. At equal velocities (`S=1`) it is 0.694 and 24.9 kPa.
