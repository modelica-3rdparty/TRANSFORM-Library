---
title: Sizes of a shell with baffles
class: TRANSFORM.Fluid.ClosureRelations.Geometry.Models.BaffledShell_Sizes
kind: component
summary: One record holds the sizes and counts of a shell-and-tube heat exchanger with segmental baffles. From it follow the areas for the flow across the tubes, through the window beside a baffle and through the gaps. The friction and heat transfer models of the shell side read them.
limit: The numbers of rows, gaps and tubes in the windows come from the drawing of the tube layout. A wrong count is noticed only when it cannot belong to the other sizes.
scope:
  code: Through the parts of the pressure loss that use the areas
  validation: Does not apply, the sizes are given
not_applicable:
  calculation: The areas are formulas. Nothing is divided in space or time.
none:
  validation: Areas have no measurement of their own. The pages of the friction and heat transfer models say what has been compared with measurements.
checks:
- kind: code
  what: "Pressure loss of the flow across the tubes, between two baffles and at an end, which follows from the area across the tubes and the gaps"
  reference: Equations of the source, calculated outside Modelica [Gaddis2010]
  test: TRANSFORMTest.HeatExchangers.BaffledShell_WorkedExamples
  vars: ["unitTests.x[3]", "unitTests.x[4]"]
  page: baffled-shell
- kind: code
  what: "Pressure loss of one window, which follows from the area of the window"
  reference: Equations of the source, calculated outside Modelica [Gaddis2010]
  test: TRANSFORMTest.HeatExchangers.BaffledShell_WorkedExamples
  vars: ["unitTests.x[5]"]
  page: baffled-shell
- kind: code
  what: "Pressure loss of a shell whose narrowest gap is the one to the next row, without gaps between baffles and shell"
  reference: Equations of the source, calculated outside Modelica [Gaddis2010]
  test: TRANSFORMTest.HeatExchangers.BaffledShell_Losses
  vars: ["unitTests.x[2]"]
  page: baffled-shell
not_covered: |
  - The areas one by one in a test. The example below compares them with a calculation by hand.
  - Baffles other than single segmental ones.
references:
- {key: Gaddis2010, text: "E. S. Gaddis, V. Gnielinski. In: *VDI Heat Atlas*, 2nd edition, 2010. Pages 1092-1105."}
---
## Choosing

| Need | Class |
| --- | --- |
| Enter the sizes of a shell | The record `BaffledShell` |
| All areas and ratios, with checks of the entries | `BaffledShell_Sizes`. The friction and heat transfer models contain it. |
| One area alone | The functions `gap_TubeRow`, `crossArea_TubeBundle`, `crossArea_BaffleWindow` and `crossArea_BaffleGaps` |
| Channels between the rods of a hexagonal bundle with wire spacers, no shell with baffles | `channels_WireWrappedRodBundle` |

## Equations

All areas are those of [Gaddis2010]. The symbols are the names in the record; $D_B$ stands for `DB`.

**Gap between two tubes that limits the flow:** $e = s_1 - d_o$, the gap in a row. For staggered tubes with $s_2/d_o < \frac{1}{2}\sqrt{2 s_1/d_o + 1}$, the two gaps to the next row are together narrower than one in the row. Then

$$e = \sqrt{(s_1/2)^2 + s_2^2} - d_o$$

**Across the tubes,** at the center line of the shell between two baffles:

$$A_{cross} = S\, (2 e_1 + n_{es}\, e)$$

**Window** beside the cut of a baffle, less the tubes in it, with the central angle $\gamma = 2 \arccos(1 - 2H/D_l)$:

$$A_{window} = \frac{\gamma}{8} D_i^2 - \frac{(D_l - 2H) D_l}{4} \sin\frac{\gamma}{2} - \frac{n_W}{2} \frac{\pi d_o^2}{4}$$

**Gaps** of one baffle, at the shell and around the tubes that pass through it:

$$A_{leak} = \frac{\pi}{4} (D_i^2 - D_l^2) \left(1 - \frac{\gamma}{2\pi}\right) + \left(n_T - \frac{n_W}{2}\right) \frac{\pi}{4} (d_B^2 - d_o^2)$$

Two ratios go into the correction factors of the method: the leakage $R_L = A_{leak}/A_{cross}$, and the bypass around the bundle $R_B = S \max(0,\; D_i - D_B - e)/A_{cross}$.

## Assumptions and limits

| Quantity | Range | Outside |
| --- | --- | --- |
| Distance of the baffles, $S/D_i$ | 0.2 to 1 | Warning |
| Baffle cut, $H/D_i$ | 0.15 to 0.4 | Warning |
| Smallest distance of the tube centers over $d_o$ | 1.2 to 2 | Warning |
| $D_i/d_o$ | Above 10 | Warning |
| Bypass $R_B$ | At most 0.5 | Warning |
| Distance of the tube centers, also $2 s_2$ between staggered tubes two rows apart | Above $d_o$ | The run stops |
| Holes, baffle and bundle | $d_B \ge d_o$. $D_l$, `DB` and `D_BE` at most $D_i$ | The run stops |
| Baffle cut $H$ | Between 0 and half of $D_l$ | The run stops |
| Number of tubes | $n_W \le n_T$, $n_T d_o^2 < D_i^2$ | The run stops |
| `nes`, `n_MR`, `n_MRE`, `S_E_a`, `S_E_b` | Above 0 | The run stops |

The check of the number of tubes compares areas only. Whether the layout fits must be seen in the drawing.

The baffles are single segmental ones: plates with one straight cut, turned by 180° from one to the next.

## Use

{{figure baffled-shell | The sizes of the record along the shell, across it, and at the tubes. The blue line is the path of the flow. In the section, the tubes above the edge of the baffle are those in one window.}}

- **Enter the record once** and give it as `shell` to both `HeatTransfer_shell` and `FlowModel_shell` of the heat exchanger, as in the example.
- **The geometry of the heat exchanger is entered separately,** and nothing compares it with the record. In `ShellAndTubeHX`, `D_o_shell` is $D_i$, `nTubes` is $n_T$ without blind tubes, which leaves their volume in the fluid of the shell, and `length_shell` is $S_{E,a} + (n_{Baffles} - 1) S + S_{E,b}$, plus the thickness of the baffles.

Count these from the drawing of the tube layout. An average, such as 15.5, is allowed.

| Name | Count |
| --- | --- |
| `n_T` | All tubes, with blind and support tubes |
| `n_W` | Tubes in **both** windows, upper plus lower |
| `nes` | Gaps between tubes along the center line of the shell. If the gap to the next row limits the flow, count along that zigzag line. |
| `n_MR` | Rows crossed between the edges of two neighboring baffles |
| `n_MRE` | Rows crossed between a tube sheet and the next baffle |
| `n_RW` | Rows in **one** window |
| `n_s` | Pairs of sealing strips, 0 by default |

- `DB` is the circle around the tubes between the baffle edges, `D_BE` the circle around all tubes. They are equal by default.
- **Nozzles:** `d_N_a` and `d_N_b` are their diameters. A diameter of 0 leaves out the loss of that nozzle.
- What the areas are used for: [pressure loss](../../PressureLoss/Models/DistributedPipe_1D/BaffledShell_BellDelaware.html) and [heat transfer](../../../../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/ExternalFlow/Nu_BellDelaware_BaffledShell.html) of the shell side.

## Example

Hot water flows across 250 tubes in a shell of 0.6 m with eight baffles. Cold water flows through the tubes in one pass.

{{code shell-side-geometry.mo}}

The length of the shell leaves out the thickness of the baffles.

The gap that limits the flow is that in a row, 7 mm, because $s_2/d_o$ = 1.108 is above the bound of 0.943. The areas, as in the calculation by hand, are 0.0420 m² across the tubes, 0.0347 m² in a window and 0.0103 m² through the gaps, so $R_L$ = 0.245 and $R_B$ = 0.196. The flow model turns them into a pressure loss of 2.8 kPa from nozzle to nozzle.
