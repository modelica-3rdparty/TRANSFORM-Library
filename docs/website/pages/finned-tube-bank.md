---
title: Heat transfer across a bank of finned tubes (Briggs and Young)
class: TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.FlowAcrossFinnedTubeBundles_BriggsYoung
kind: correlation
summary: This model calculates the heat transfer coefficient of a gas that flows across a staggered bank of tubes with round fins, as on the air side of an air cooler. The area and the efficiency of the fins are in the coefficient.
limit: Holds for six rows or more, tubes in equilateral triangles, and Reynolds numbers of 1100 to 18 000 in the narrowest gap. There is no warning outside this range.
scope:
  code: Model with both positions of the narrowest gap
  validation: No measurement compared yet beyond those behind the formula
not_applicable:
  calculation: The model evaluates a formula. Nothing is divided in space or time.
none:
  validation: The correlation was fitted to measurements with air [Briggs1963]. How well it meets them is not shown here, and no other measurement has been compared yet.
checks:
- kind: code
  what: "Air at rest beside a hot wall, then with flow: coefficient at rest, and outlet temperature with flow"
  reference: Correlation at a Reynolds number of 50, and heat balances of three volumes, solved outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.TubeBank_StartAtRest
  vars: ["unitTests.x[2]", "unitTests.x[4]"]
  unit: K
  page: wall-heat-transfer-models
- kind: code
  what: "Heat transfer coefficient on the fins, two banks with the narrowest gap in the row and on the diagonal, air at 4 m/s forward and 3 m/s backward, and air at rest, held at a Reynolds number of 50"
  reference: Equation of the source, calculated outside Modelica [Saari], with the exponent 0.1134
  test: TRANSFORMTest.Fluid.ClosureRelations.TubeBank_BriggsYoung
  vars: ["unitTests.x[1]", "unitTests.x[4]", "unitTests.x[7]"]
  page: wall-heat-transfer-models
- kind: code
  what: "The same: coefficient for the outside of the tubes without fins, and the heat flow from the wall"
  reference: The same with the efficiency of a ring fin from Bessel functions, calculated outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.TubeBank_BriggsYoung
  vars: ["unitTests.x[2]", "unitTests.x[3]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[8]"]
  page: wall-heat-transfer-models
not_covered: |
  - Measurements of a finned tube bank or of an air cooler.
  - Fewer than six rows, and arrangements other than equilateral triangles.
  - The pressure loss of the bank. TRANSFORM has no correlation for it.
references:
- {key: Briggs1963, text: "D. E. Briggs, E. H. Young. *Convection Heat Transfer and Pressure Drop of Air Flowing across Triangular Pitch Banks of Finned Tubes.* Chemical Engineering Progress Symposium Series 59 (41), 1-10, 1963."}
- {key: Saari, text: "J. Saari. *Heat Exchanger Dimensioning.* Lappeenranta University of Technology. Equations 6.37 to 6.39. It prints the last exponent as 0.113; with 0.1134 Nu is up to 0.1 % larger."}
- {key: ht, text: "C. Bell and others. *ht: Heat transfer component of Chemical Engineering Design Library*, function `h_Briggs_Young`, which cites [Briggs1963]. https://github.com/CalebBell/ht"}
---
## Choosing

| Case | Class |
| --- | --- |
| The air side of a heat exchanger or of `GenericPipe_MultiTransferSurface` with finned tubes | `FlowAcrossFinnedTubeBundles_BriggsYoung`, offered in the list `HeatTransfer` |
| The Nusselt number alone, or a heat transfer model of your own | `Nu_BriggsYoung_FlowAcrossFinnedTubeBanks`. It knows nothing of the efficiency of the fins |
| Tubes without fins | [Tube bank](../../../../../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/ExternalFlow/Nu_Grimison_FlowAcrossTubeBanks.html) |

## Equations

$$Nu = \frac{\alpha_{fin} D}{\lambda} = 0.134\, Re_{max}^{0.681}\, Pr^{1/3} \left(\frac{s}{H}\right)^{0.2} \left(\frac{s}{t}\right)^{0.1134}$$

$D$ is the diameter of the tube without fins, $D_{fin}$ that of the fins, $H = (D_{fin} - D)/2$ their height, $t$ their thickness (`th_fin`), and $s$ the gap between two fins, `pitch_fin` minus `th_fin`.

$Re_{max}$ belongs to $D$ and to the velocity in the narrowest gap. A tube with its fins blocks the mean width $b = D + (D_{fin} - D)\, t/(s + t)$. With the Reynolds number $Re$ in front of the bank, the pitch $S_T$ in the row and $S_L$ between rows:

$$Re_{max} = Re\, \frac{S_T}{\min\left(S_T - b,\ 2 (S_D - b)\right)}, \qquad S_D = \sqrt{S_L^2 + (S_T/2)^2}$$

Below $Re_{max} = 100$, far outside the range, the code uses

$$Re_{used} = 50 + \frac{Re_{max}^2}{200}$$

It meets $Re_{max}$ at 100 with the same slope and stays at 50 for a fluid at rest. A power law would have an infinite slope there: a gas at rest that is heated expands, and the small flow would drive its own heat transfer, which stops the solver.

The coefficient $\alpha_{fin}$ holds on the fins and on the open tube between them. The model returns the coefficient for the outside of the tube without fins:

$$\alpha = \alpha_{fin}\, \frac{\eta A_{fin} + A_{open}}{\pi D (s + t)}$$

$A_{fin}$ and $A_{open}$ are the areas of one fin and of the open tube up to the next fin. The efficiency $\eta$ is that of a [ring fin](../../../../../HeatAndMassTransfer/FinEfficiency/RectangleAnnular.html).

## Assumptions and limits

| Quantity | Range | Outside |
| --- | --- | --- |
| Reynolds number $Re_{max}$ | 1100 to 18 000 | The formula goes on, without a warning |
| Rows | Six or more | No correction for fewer rows |
| Arrangement | Equilateral triangles, $S_D = S_T$ | The formula goes on, without a warning |
| Tube diameter $D$ | 11 to 41 mm | The formula goes on, without a warning |
| Gap $s$ | 1.3 to 4.1 mm | The formula goes on, without a warning |
| Fin height $H$, thickness $t$ | 1.4 to 17 mm, 0.3 to 2 mm | The formula goes on, without a warning |
| Pitch $S_T$ | 25 to 111 mm | The formula goes on, without a warning |
| Fins of neighboring tubes | Must not overlap: $S_T$, $S_D$ and $2 S_L$ at least $D_{fin}$ | The run stops with a message |

The ranges are those of [Saari], for the fins and the pitch those of [ht].

The fins touch the tube without a thermal resistance. The properties of the gas are taken at its own temperature.

## Use

- **Area in the geometry:** the outside of the tubes **without** fins. This is the default of the geometries `GenericHX` and `StraightPipeHX`; in the geometry of a pipe it has to be set. If the area of the fins is given there too, they count twice.
- **Cross section in the geometry:** the full area in front of the bank, without taking off the tubes. `ShellAndTubeHX` takes them off, so use `StraightPipeHX` in a heat exchanger.
- For a resistance between fin and tube, or for dirt, set `Rs_add` in the heat transfer model.
- In a heat exchanger let the air be the shell side, in counter flow to the liquid. This describes a liquid that passes through the rows one after the other. One volume for each row gives too little heat, in the example, with the full air flow, 824 kW where six real passes across the air give 901 kW. Take several volumes for each row, and compare with twice as many. `TRANSFORM.HeatExchangers.Examples.AirWater_FinnedTubes` is an air cooler built this way.
- The pressure loss of the bank has to be given, for instance with a [NominalLoss](../../../../FittingsAndResistances/NominalLoss.html) in front of it.

## Example

Air at 1 bar and 300 K flows at 3 m/s towards tubes of 25.4 mm with aluminum fins.

{{code finnedtubebank.mo}}

The result is a Reynolds number of 4766 in front of the bank, a Nusselt number of 48.9 and 50.4 W/(m²·K) on the fins, whose efficiency is 0.86. For the outside of the tubes without fins this is 1035 W/(m²·K).
