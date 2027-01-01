---
title: Heat transfer in a shell with baffles, Bell-Delaware
class: TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.Nu_BellDelaware_BaffledShell
kind: correlation
summary: "The Bell-Delaware method gives the average heat transfer coefficient of the shell side of a shell-and-tube heat exchanger with segmental baffles. It takes the coefficient of one tube row in cross flow and corrects it for the bundle, the windows, the leaks and the bypass. The function gives the Nusselt number, the model uses it in a heat exchanger."
limit: "For the one measured shell known here, the published method gives a coefficient 33 to 37 % above the measured one. Correct with `CF` if you have a measurement."
scope:
  code: Coefficient of three shells, forward and reverse flow
  validation: Only the published method against one measured shell, 33 to 37 % too high
not_applicable:
  calculation: The function is a formula for the whole shell. Nothing is divided in space or time.
none:
  validation: "No test compares this code with a measurement. In a published comparison, the same method is 33 to 37 % above the coefficient measured on a shell of 200 mm with 85 tubes and 9 baffles, cooled water [Cieslinski2026]. The function of the library, with the sizes that the paper does not give assumed, is 27 to 31 % above one of these points. The [analysis page](https://github.com/WyrdLab/TRANSFORM-UnitTests/blob/main/docs/validation/baffled-shell/README.md) has the details."
checks:
- kind: code
  what: "Heat transfer coefficient of a shell with 66 tubes of 25 mm, water at 60 °C, wall at 50 °C"
  reference: Published equations, calculated outside Modelica, and at full flow 3324 W/(m²·K), a value quoted in an older example of the library [Gaddis2010]
  test: TRANSFORMTest.HeatExchangers.BaffledShell_WorkedExamples
  vars: ["unitTests.x[1]"]
  page: baffled-shell
  note: Limit and result shown are those of the quoted value. Against the equations the limit is 0.0001 %.
- kind: code
  what: "Heat transfer coefficient of a shell with sealing strips, reverse and forward flow, Prandtl number 2.4"
  reference: The same equations, calculated outside Modelica
  test: TRANSFORMTest.HeatExchangers.BaffledShell_Losses
  vars: ["unitTests.x[9]"]
  page: baffled-shell
- kind: code
  what: "Mean coefficient of `BaffledShell_BellDelaware` in a heat exchanger with 1, 5 and 20 volumes, constant properties"
  reference: The same equations, calculated outside Modelica
  test: TRANSFORMTest.HeatExchangers.BaffledShell_Volumes
  vars: ["unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: baffled-shell
not_covered: |
  - Measured values given as numbers together with the full geometry.
  - The worked example of the source. The function gives 3311 W/(m²·K) where an older example of the library quotes 3324; that number has not been confirmed from the book.
  - Gases, which are outside the range of the method.
references:
- {key: Gaddis2010, text: "E. S. Gaddis, V. Gnielinski. In: *VDI Heat Atlas*, 2nd edition, 2010. Pages 731-741."}
- {key: Cieslinski2026, text: "J. T. Cieslinski et al. Heat Transfer and Pressure Drop in a Shell-and-Tube Heat Exchanger with Segmental Baffles. *Energies* 19(7), 1760, 2026. [doi:10.3390/en19071760](https://doi.org/10.3390/en19071760)"}
---
## Choosing

| Case | Class |
| --- | --- |
| Shell side of a heat exchanger [divided along its length](../../../../../../HeatExchangers/GenericDistributed_HX.html) | The model `BaffledShell_BellDelaware` |
| Your own equations | The function `Nu_BellDelaware_BaffledShell` |

For flow across a bundle without a shell and baffles, see [tube banks](../../../../../../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/ExternalFlow/Nu_Grimison_FlowAcrossTubeBanks.html).

## Equations

The record of the [shell](../../../../../../Fluid/ClosureRelations/Geometry/Models/BaffledShell_Sizes.html) holds all sizes; the names below are those of the record. With the flow length $l = \pi d_o/2$, the mass flow rate $\dot m$, without its sign, and the viscosity $\mu$ [Gaddis2010]:

$$Re_\psi = \frac{1}{\psi}\, \frac{\dot m\, l}{D_i\, S\, \mu}, \qquad \psi = 1 - \frac{\pi}{4a} \ (b \ge 1), \qquad \psi = 1 - \frac{\pi}{4ab} \ (b < 1)$$

where $a = s_1/d_o$ and $b = s_2/d_o$. A single row of tubes has

$$Nu_{row} = 0.3 + \sqrt{Nu_{lam}^2 + Nu_{turb}^2}, \qquad Nu_{lam} = 0.664 \sqrt{Re_\psi}\, Pr^{1/3}, \qquad Nu_{turb} = \frac{0.037\, Re_\psi^{0.8}\, Pr}{1 + 2.443\, Re_\psi^{-0.1} (Pr^{2/3} - 1)}$$

and the coefficient of the shell side is, with the conductivity $\lambda$ of the fluid,

$$\alpha = f_A\, f_G\, f_L\, f_B\, f_P\, Nu_{row}\, \frac{\lambda}{l}$$

| Factor | Stands for | Equation |
| --- | --- | --- |
| $f_A$ | Rows behind each other | $1 + \dfrac{2}{3b}$ staggered, $1 + \dfrac{0.7\,(b/a - 0.3)}{\psi^{1.5} (b/a + 0.7)^2}$ in line |
| $f_G$ | Tubes in the windows | $1 - R_G + 0.524\, R_G^{0.32}$ with $R_G = n_W/n_T$ |
| $f_L$ | Leakage through the gaps of a baffle | $c + (1 - c)\, e^{-1.5\, A_{leak}/A_{cross}}$ with $c = 0.4\, A_{tubes}/A_{leak}$, and 1 without gaps |
| $f_B$ | Bypass around the bundle | $e^{-\beta R_B (1 - (2 n_s/n_{MR})^{1/3})}$, and 1 for $n_s \ge n_{MR}/2$ |
| $f_P$ | Properties at the wall | $(Pr/Pr_w)^{0.25}$ for $Pr > Pr_w$, else $(Pr/Pr_w)^{0.11}$ |

$A_{tubes}$ is the part of the leak area $A_{leak}$ that lies around the tubes. The page of the [shell](../../../../../../Fluid/ClosureRelations/Geometry/Models/BaffledShell_Sizes.html) has the equations of the areas and of $R_B$. $\beta$ is 1.5 below $Re_\psi$ = 100 and 1.35 above, joined smoothly between 80 and 120.

{{figure bell-delaware-factors | The shell of the example, water at 60 °C, wall at 40 °C. The figure uses the equations of the function.}}

## Assumptions and limits

| Quantity | Range [Gaddis2010] | Outside |
| --- | --- | --- |
| $Re_\psi$ | 10 to 100 000 | No message. Below about 2, the value is held, and it goes to 1 at rest |
| $Pr$ | 3 to 1000 | No message |
| Fluid | Liquid, one phase | No message |
| Wall | Below the boiling point of the liquid | No message. The Prandtl number at the wall becomes that of vapor, and the run can stop there |
| $S/D_i$ | 0.2 to 1 | Warning in the model, none in the function |
| $R_B$ | At most 0.5 | Warning in the model, none in the function |
| Smallest distance of the tube centers over $d_o$ | 1.2 to 2.2 | Warning in the model outside 1.2 to 2, none in the function |
| $H/D_i$ and $D_i/d_o$ | Not stated for the coefficient | Warning in the model outside the range of the pressure loss: 0.15 to 0.4, and above 10 |
| $R_G$ and $A_{leak}/A_{cross}$ | At most 0.8 | No message |
| $f_G\, f_L\, f_B$ | At least 0.3 | No message |

- **One average for the whole shell.** The method does not tell windows, baffle spaces and ends apart. The model evaluates it in each volume with the flow and the properties there. The baffle distance $S$ stands for the end spaces too.
- **Clean tubes.** Fouling is not included.
- **Single segmental baffles** and plain tubes only.

## Use

- **In a heat exchanger,** give the record to `HeatTransfer_shell` and, with the [pressure loss](../../../../../../Fluid/ClosureRelations/PressureLoss/Models/DistributedPipe_1D/BaffledShell_BellDelaware.html) of the same name, to `FlowModel_shell`:

```modelica
redeclare model HeatTransfer_shell =
    TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.BaffledShell_BellDelaware (
      shell=shell),
redeclare model FlowModel_shell =
    TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.BaffledShell_BellDelaware (
      shell=shell)
```

- **The area of the tubes** comes from the geometry of the exchanger, not from the record. Take `ShellAndTubeHX`. The page of the [shell](../../../../../../Fluid/ClosureRelations/Geometry/Models/BaffledShell_Sizes.html) has a complete example.
- **`CF`** of the model multiplies the heat flow between fluid and wall. A measured coefficient 25 % below the calculated one needs `CF = 0.75`. The variable `alphas` still shows the calculated one.
- **The function** takes the Reynolds number of the empty shell, $\dot m\, l/(D_i S \mu)$, and the length in its Nusselt number is $l$, not the tube diameter.

## Example

Water at 60 °C flows across 250 tubes with 5 to 30 kg/s; the tubes have 40 °C. The shell is that of the example on the page of the [shell](../../../../../../Fluid/ClosureRelations/Geometry/Models/BaffledShell_Sizes.html).

{{code bell-delaware-heat.mo}}

| Flow | Coefficient | By hand |
| --- | --- | --- |
| 5 kg/s | 1611 W/(m²·K) | 1611 W/(m²·K) |
| 30 kg/s | 5540 W/(m²·K) | 5540 W/(m²·K) |

By hand for 30 kg/s: $Re_\psi$ = 43 617, $Nu_{row}$ = 360.7, and the factors $f_A$ = 1.602, $f_G$ = 1.018, $f_L$ = 0.771, $f_B$ = 0.767 and $f_P$ = 0.961 give a Nusselt number of 334.2.
