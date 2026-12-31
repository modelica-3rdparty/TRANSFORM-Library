---
title: Heat transfer across a tube bank (Grimison)
class: TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.Nu_Grimison_FlowAcrossTubeBanks
kind: correlation
summary: This function calculates the average Nusselt number of a bank of round tubes with gas flowing across it. It takes the arrangement of the tubes, the two pitches and the number of rows.
limit: Holds for Reynolds numbers of 2000 to 40 000 in the narrowest gap and Prandtl numbers above 0.7. There is no warning outside this range.
scope:
  code: Function inside the tables of pitches, pipe models also outside
  validation: No measurement compared yet beyond those behind the formula
not_applicable:
  calculation: The function evaluates a formula. Nothing is divided in space or time.
none:
  validation: The correlation was fitted to measurements with gases [Grimison1937]. How well it meets them is not shown here, and no other measurement has been compared yet.
checks:
- kind: code
  what: "Water at rest beside a hot wall, then with flow: coefficient at rest, and outlet temperature with flow"
  reference: Correlation at a Reynolds number of 50, and heat balances of three volumes, solved outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.TubeBank_StartAtRest
  vars: ["unitTests.x[1]", "unitTests.x[3]"]
  unit: K
  page: wall-heat-transfer-models
- kind: code
  what: "Nusselt number of aligned tubes in 4 rows, three Reynolds numbers"
  reference: Equations and tables of the source, calculated outside Modelica [Incropera2007]
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.SinglePhase_Nusselt
  vars: ["unitTests.x[1]"]
  page: single-phase-nusselt
- kind: code
  what: "Nusselt number of staggered tubes in 2 and 12 rows, with the narrowest gap on the diagonal and in the row, three Reynolds numbers each"
  reference: Equations and tables of the source, calculated outside Modelica [Incropera2007]
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.SinglePhase_Nusselt
  vars: ["unitTests.x[2]", "unitTests.x[3]"]
  page: single-phase-nusselt
- kind: code
  what: "Heat transfer coefficient in the pipe models, staggered tubes in 12 rows and aligned tubes in 4 rows, air at 8 m/s forward and backward"
  reference: Equations and tables of the source, calculated outside Modelica [Incropera2007]
  test: TRANSFORMTest.Fluid.ClosureRelations.TubeBank_Grimison
  vars: ["unitTests.x[1]", "unitTests.x[3]", "unitTests.x[5]"]
  page: wall-heat-transfer-models
- kind: code
  what: "The same with pitches outside the tables: aligned 5 by 5 and 2 by 1, staggered 4 by 0.55 tube diameters, 12 rows"
  reference: The same, with the constants at the edge of the tables
  test: TRANSFORMTest.Fluid.ClosureRelations.TubeBank_Grimison
  vars: ["unitTests.x[2]", "unitTests.x[4]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: wall-heat-transfer-models
not_covered: |
  - Measurements of a tube bank.
  - The function alone, with pitches outside the tables.
  - The ten staggered spacings for which the source has no constants.
references:
- {key: Grimison1937, text: "E. D. Grimison. *Correlation and Utilization of New Data on Flow Resistance and Heat Transfer for Cross Flow of Gases over Tube Banks.* Transactions of the ASME 59, 583-594, 1937. [doi:10.1115/1.4020557](https://doi.org/10.1115/1.4020557)"}
- {key: Incropera2007, text: "F. P. Incropera, D. P. DeWitt, T. L. Bergman, A. S. Lavine. *Fundamentals of Heat and Mass Transfer*, 6th edition, 2007. Equations 7.60 to 7.63, Tables 7.5 and 7.6."}
---
## Choosing

| Case | Class |
| --- | --- |
| The Nusselt number alone, or a heat transfer model of your own | `Nu_Grimison_FlowAcrossTubeBanks` |
| Heat transfer in a pipe model whose fluid flows across the tubes | `FlowAcrossTubeBundles_Grimison`, offered in the list `HeatTransfer` of the pipe |

## Equations

$$Nu = 1.13\, C_1\, C_2\, Re_{max}^{m}\, Pr^{1/3}$$

$C_1$ and $m$ depend on the pitches in the row, $S_T$, and between rows, $S_L$, over the tube diameter $D$. All pitches are measured from center to center. $C_2$ corrects for fewer than ten rows. All three are read from the tables of [Incropera2007] with straight lines between the points.

$Re_{max}$ belongs to the velocity in the narrowest gap between the tubes. It follows from the Reynolds number $Re$ in front of the bank:

- Narrowest gap in the row:

$$Re_{max} = Re\, \frac{S_T}{S_T - D}$$

- Narrowest gap on the diagonal, which only staggered tubes can have, when $2 (S_D - D) < S_T - D$:

$$Re_{max} = Re\, \frac{S_T}{2 (S_D - D)}, \qquad S_D = \sqrt{S_L^2 + (S_T/2)^2}$$

Below $Re_{max} = 100$, far outside the range, the code uses

$$Re_{used} = 50 + \frac{Re_{max}^2}{200}$$

It meets $Re_{max}$ at 100 with the same slope and stays at 50 for a fluid at rest. A power law would have an infinite slope there: a fluid at rest that is heated expands, and the small flow would drive its own heat transfer, which stops the solver.

## Assumptions and limits

| Quantity | Range | Outside |
| --- | --- | --- |
| Reynolds number $Re_{max}$ | 2000 to 40 000 | The formula goes on, without a warning |
| Prandtl number | Above 0.7 | The formula goes on, without a warning |
| Free gap between tubes | $S_T > D$. Aligned: also $S_L > D$. Staggered: also $S_D > D$, and $2 S_L > D$ from three rows on | The run stops with a message. Aligned tubes with $S_L \le D$ give a warning and the constants of the nearest edge |
| $S_T/D$ | 1.25 to 3 | Constants of the nearest edge |
| $S_L/D$, aligned tubes | 1.25 to 3 | Constants of the nearest edge |
| $S_L/D$, staggered tubes | 0.6 to 3 | Constants of the nearest edge |
| Rows | 1 to 10 | No change above 10 |

The source has no constants for ten staggered spacings: $S_L/D$ of 0.6 with $S_T/D$ of 1.25, 1.5 and 2; 0.9 with 1.25 and 1.5; 1 with 1.25, 2 and 3; 1.125 with 1.25 and 1.5. The function fills them from the neighbors in $S_L/D$, so there and between them the result does not rest on measurements.

## Use

{{figure tube-bank | Tube bank seen along the tubes, with air (Prandtl number 0.71) from the left. The figure uses the equations and tables of the function.}}

- Calculate `Re` with the velocity **in front of** the bank, positive in both directions of flow, and the diameter of the tubes. The function finds the narrowest gap by itself.
- Take the properties at the film temperature, the mean of the temperatures of fluid and wall [Incropera2007]. The pipe model described below takes them at the temperature of the fluid.
- **In a pipe model,** set `use_HeatTransfer = true` and choose `FlowAcrossTubeBundles_Grimison` as `HeatTransfer`. Set the outer diameter `D` and both pitches. In the model for several surfaces both pitches are `D` by default: without `S_T` the run stops with a message, without `S_L` it gives a warning.
- **Two areas in the geometry of the pipe:** the cross section is the full area in front of the bank, without taking off the tubes. The heat transfer area (`surfaceArea` in `StraightPipe`) is the outside of all tubes; its default, perimeter times length of the pipe, is wrong here.

## Example

Air at 1 bar, with a film temperature of 300 K, flows at 5 m/s across 8 rows of staggered tubes of 20 mm.

{{code tubebank.mo}}

The result is a Reynolds number of 6254 in front of the bank, a Nusselt number of 116.4 and a heat transfer coefficient of 152 W/(m²·K).
