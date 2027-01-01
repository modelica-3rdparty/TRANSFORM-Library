---
title: Pressure loss in a shell with baffles, Bell-Delaware
class: TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.BaffledShell_BellDelaware
kind: correlation
summary: "The Bell-Delaware method gives the pressure loss of the shell side of a shell-and-tube heat exchanger with segmental baffles, from nozzle to nozzle. It adds the losses across the tubes, in the windows and in the nozzles. The model uses it in a heat exchanger, the functions give the loss or the flow for your own equations."
limit: "The stated uncertainty of the method is ±35 %. For the one measured shell known here, the published method gives about 20 % less than the measured loss."
scope:
  code: Loss of four shells, with reversed flow for three. Its parts in forward flow
  validation: The published method against one measured shell, about 20 % too low
not_applicable:
  calculation: The loss is a formula for the whole shell. With constant properties the number of volumes only shares it out, and a test shows the same loss with 1, 5 and 20.
none:
  validation: "No test compares this code with a measurement. In a published comparison, the same method is about 20 % below the loss measured on a shell of 200 mm with 85 tubes and 9 baffles [Cieslinski2026]. Most of that loss is in the nozzles, and their diameter is not given, so the comparison cannot be repeated with the library."
checks:
- kind: code
  what: "Pressure loss from nozzle to nozzle of a shell with 258 tubes"
  reference: Published equations, calculated outside Modelica, and at full flow 3200 Pa, a value quoted in an older example of the library [Gaddis2010]
  test: TRANSFORMTest.HeatExchangers.BaffledShell_WorkedExamples
  vars: ["unitTests.x[2]"]
  page: baffled-shell
  note: Limit and result shown are those of the quoted value. Against the equations the limit is 0.0001 %.
- kind: code
  what: "Its parts in forward flow: across the tubes between two baffles and at an end, one window, both nozzles"
  reference: The same equations
  test: TRANSFORMTest.HeatExchangers.BaffledShell_WorkedExamples
  vars: ["unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]"]
  page: baffled-shell
- kind: code
  what: "Pressure loss of three shells from full reverse to full forward flow: unequal ends with sealing strips, narrow rows, in-line tubes"
  reference: The same equations, calculated outside Modelica
  test: TRANSFORMTest.HeatExchangers.BaffledShell_Losses
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: baffled-shell
- kind: code
  what: "Flow calculated back from these losses by `m_flow_of_dp`"
  reference: The flow that was given
  test: TRANSFORMTest.HeatExchangers.BaffledShell_Losses
  vars: ["unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: baffled-shell
- kind: code
  what: "Friction loss and static head of two unequal segments of the model, molten salt that cools"
  reference: The same equations with the properties of each segment, outside Modelica
  test: TRANSFORMTest.HeatExchangers.BaffledShell_FlowModel
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: baffled-shell
- kind: code
  what: "Pressure loss of a heat exchanger with 1, 5 and 20 volumes, both flow directions, constant properties"
  reference: The same equations, calculated outside Modelica
  test: TRANSFORMTest.HeatExchangers.BaffledShell_Volumes
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: baffled-shell
- kind: code
  what: "Viscosity at the wall temperature of a gas mixture, 2 and 20 % hydrogen by mass in nitrogen, wall up to 100 K warmer"
  reference: Formula of Wilke with tabulated viscosities, outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.WallState_GasMixture
  result: "Within 5 %"
  note: The test calculates this viscosity with the heat transfer model of a pipe. This model has the same equation.
  page: wall-heat-transfer-models
not_covered: |
  - Measured values given as numbers together with the full geometry.
  - The worked example of the source. The function gives 3185 Pa where an older example of the library quotes 3200 Pa; that number has not been confirmed from the book.
  - Where in the shell the pressure falls. The model spreads the loss evenly over the length.
references:
- {key: Gaddis2010, text: "E. S. Gaddis, V. Gnielinski. In: *VDI Heat Atlas*, 2nd edition, 2010. Pages 1092-1105."}
- {key: Cieslinski2026, text: "J. T. Cieslinski et al. Heat Transfer and Pressure Drop in a Shell-and-Tube Heat Exchanger with Segmental Baffles. *Energies* 19(7), 1760, 2026. [doi:10.3390/en19071760](https://doi.org/10.3390/en19071760)"}
---
## Choosing

| Case | Class |
| --- | --- |
| Shell side of a heat exchanger [divided along its length](../../../../../HeatExchangers/GenericDistributed_HX.html) | The model `BaffledShell_BellDelaware` |
| Loss of the whole shell from the flow | The function `dp_of_m_flow` |
| Flow from the loss | The function `m_flow_of_dp` |
| One part alone | `fRe2_CentralCross`, `fRe2_EndCross`, `fRe2_Window` and `fRe2_Nozzle` |

The functions are in the package `BellDelawareSTHX_ShellSide`. Its subpackage `Internal` holds their factors and derivatives; you do not need them.

## Equations

For $n_B$ baffles, the friction loss is the sum of its parts [Gaddis2010]:

$$\Delta p = (n_B - 1)\, \Delta p_{central} + \Delta p_{end,a} + \Delta p_{end,b} + n_B\, \Delta p_{window} + \Delta p_{nozzle,a} + \Delta p_{nozzle,b}$$

The names of sizes and counts are those of the record, and the page of the [shell](../../../../../Fluid/ClosureRelations/Geometry/Models/BaffledShell_Sizes.html) has the areas $A_{cross}$, $A_{window}$, $A_{leak}$ and the ratio $R_B$. With the density $\rho$, the viscosity $\mu$ and the mass flow rate $\dot m$ without its sign:

| Part | Loss | Velocity |
| --- | --- | --- |
| Across the tubes, between two baffles | $\xi\, n_{MR}\, f_L\, f_B\, \rho w^2/2$ | $w = \dot m/(\rho A_{cross})$ |
| Across the tubes, at an end | $\xi\, n_{MRE}\, f_B\, \rho w_E^2/2$ | $w_E = w\, S/S_E$ |
| Window | $\sqrt{f_{lam}^2 + f_{turb}^2}\, f_z\, f_L\, \rho w_z^2/2$ | $w_z = \dot m/(\rho \sqrt{A_{cross} A_{window}})$ |
| Nozzle of diameter $d_N$ | $C \left(\dfrac{d_N^2}{D_i^2 - n_T d_o^2}\right)^{1.14} \dfrac{d_N}{D_i} \left(\dfrac{D_{BE}}{d_N}\right)^{2.4} \rho w_N^2/2$ | $w_N$ in the nozzle |

$C$ is 3.308 where the flow enters and 2.482 where it leaves. In reversed flow the two nozzles change places, and the whole loss gets the other sign.

**Drag of a tube row,** with $Re = w\, d_o\, \rho/\mu$ ($w_E$ in place of $w$ at an end, also in $f_{zl}$ and $f_B$), $a = s_1/d_o$ and $b = s_2/d_o$, staggered tubes:

$$\xi = \frac{f_l}{Re}\, f_{zl} + \frac{f_t}{Re^{0.25}}\, f_{zt} \left(1 - e^{-(Re + 200)/1000}\right)$$

$$f_l = \frac{280 \pi \left((\sqrt{b} - 0.6)^2 + 0.75\right)}{(4ab - \pi)\, a^{1.6}}, \qquad f_t = 2.5 + \frac{1.2}{(a - 0.85)^{1.08}} + 0.4 \left(\frac{b}{a} - 1\right)^3 - 0.01 \left(\frac{a}{b} - 1\right)^3$$

If the gap to the next row limits the flow, $c = \sqrt{(a/2)^2 + b^2}$ takes the place of $a$ in $a^{1.6}$. In-line tubes have the same $f_l$ and

$$\xi = \frac{f_l}{Re}\, f_{zl} + \frac{f_t}{Re^{0.1\,b/a}}\, f_{zt} \left(1 - e^{-(Re + 1000)/2000}\right), \qquad f_t = \left(0.22 + \frac{1.2\, (1 - 0.94/b)^{0.6}}{(a - 0.85)^{1.3}}\right) 10^{0.47 (b/a - 1.5)} + 0.03\, (a - 1)(b - 1)$$

**Window,** with $Re_z = w_z\, d_o\, \rho/\mu$, the narrowest gap $e$ between two tubes, the smaller of $0.8 H/s_2$ and $2 n_{RW}$ as $n$, and $d_g$, four times $A_{window}$ over its wetted perimeter:

$$f_{lam} = \frac{56\, d_o\, n}{e\, Re_z} + \frac{52\, d_o\, S}{d_g^2\, Re_z} + 2, \qquad f_{turb} = 0.6\, n + 2$$

**Factors:**

| Factor | Stands for | Equation |
| --- | --- | --- |
| $f_{zl}$, $f_{zt}$ | Viscosity $\mu_w$ at the wall | $(\mu_w/\mu)^x$ with $x = 0.57/\left((4ab/\pi - 1) Re\right)^{0.25}$, and $(\mu_w/\mu)^{0.14}$. In the window, $f_z$ is the first, with $Re_z$, below $Re_z$ = 100 and the second above |
| $f_L$ | Leakage through the gaps of a baffle | $\exp\left(-1.33\, (1 + R_M)\, R_L^{0.8 - 0.15 (1 + R_M)}\right)$ with $R_L = A_{leak}/A_{cross}$ and $R_M$, the share of the gap at the shell in $A_{leak}$; 1 without gaps |
| $f_B$ | Bypass around the bundle | $e^{-\beta R_B (1 - (2 n_s/n_{MR})^{1/3})}$, and 1 for $n_s \ge n_{MR}/2$. $\beta$ is 4.5 below $Re$ = 100 and 3.7 above |

{{figure bell-delaware-loss | The shell of the example with a length of 2.35 m, water at 60 °C, wall at 40 °C. The figure uses the equations of the functions.}}

## Assumptions and limits

| Quantity | Range [Gaddis2010] | Outside |
| --- | --- | --- |
| $Re$ between the tubes | 1 to 50 000 | No message. `Res_cross` of the model shows it |
| Prandtl number | 3 to 1000 | No message |
| Wall | Below the boiling point of the liquid | No message. The viscosity at the wall becomes that of vapor, and the run can stop there |
| $S/D_i$ | 0.2 to 1 | Warning in the model, none in the functions |
| $H/D_i$ | 0.15 to 0.4 | Warning in the model, none in the functions |
| Smallest distance of the tube centers over $d_o$ | 1.2 to 2 | Warning in the model, none in the functions |
| $D_i/d_o$ | Above 10 | Warning in the model, none in the functions |
| $R_B$ | At most 0.5 | Warning in the model, none in the functions |
| $f_L$, $f_B$ | At least 0.4 | No message |
| $\mu_w/\mu$ in `m_flow_of_dp` | Up to about 30, from the numerics | At $Re$ of about 100 and below: one of several flows, or the run stops with a message |

- **One phase,** one shell, single segmental baffles, plain tubes.
- **Clean gaps.** Deposits close the gaps with time, and the loss rises. With $f_L$ = 0.46 in the example, tight gaps would more than double the loss of the windows and between the baffles.

## Use

- **In a heat exchanger,** give the record to `FlowModel_shell` and, with the [heat transfer](../../../../../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/ExternalFlow/Nu_BellDelaware_BaffledShell.html) of the same name, to `HeatTransfer_shell`. The page of the [shell](../../../../../Fluid/ClosureRelations/Geometry/Models/BaffledShell_Sizes.html) has a complete example.
- **Each flow segment** of the model takes the share of the loss that it has in the length of the shell, with its own flow and the properties of the side the flow comes from. It adds the static head with the mean density. The number of volumes does not have to follow the baffles.
- **Nozzles:** $d_N$ is `d_N_a` and `d_N_b` in the record. Set a diameter to 0 to leave out its loss, for example when you model the nozzle yourself. `d_N_b` takes the value of `d_N_a` unless you give it.
- **Loss or flow first:** with `from_dp = true` the model calculates the flow from the loss. Set it to false if the wall is much more viscous than the fluid.
- **The functions `fRe2_...`** return the loss coefficient times $Re^2$. The loss is `fRe2*mu^2/(2*rho*d^2)`, where `d` is `d_N` for a nozzle and `d_o` otherwise. Give `d_o` to `fRe2_CentralCross`: with its default, no flow leaks through the holes of the baffles.

## Example

The shell of the example on the page of the [shell](../../../../../Fluid/ClosureRelations/Geometry/Models/BaffledShell_Sizes.html), with 250 tubes and eight baffles, water at 60 °C and 5 to 30 kg/s. The tubes have 40 °C.

{{code bell-delaware-pressure.mo}}

| Part at 30 kg/s, by hand | Loss |
| --- | --- |
| 7 times across the tubes | 1.67 kPa |
| Both ends | 1.14 kPa |
| 8 windows | 6.03 kPa |
| Both nozzles | 1.66 kPa |
| Sum | 10.50 kPa |

The model gives 10.50 kPa at 30 kg/s and 343 Pa at 5 kg/s, by hand 343 Pa. The inverse gives the flow back.

## Implementation

$f_z$ and $\beta$ have a step at a Reynolds number of 100. The functions join both sides smoothly between 80 and 120. For tube distances of at least 1.2 $d_o$ the loss then rises steadily with the flow for $\mu_w/\mu$ up to about 50, and `m_flow_of_dp`, which searches the flow by iteration, finds it up to about 30. At low flow, the Reynolds number in $f_{zl}$ is held at about 0.5.
