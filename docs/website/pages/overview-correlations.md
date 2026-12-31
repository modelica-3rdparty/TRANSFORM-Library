---
title: Choosing a heat transfer correlation
class: TRANSFORM.HeatAndMassTransfer.ClosureRelations
kind: package
group: Heat and mass transfer correlations
summary: These functions and models give the Nusselt number, the heat transfer coefficient, the critical heat flux or the Sherwood number for a wall and a fluid. This page sorts them by the wall you have.
---
## Choosing

**Inside a pipe model, start with its own list** and `Nus_SinglePhase_2Region`; see [closure models](overview-closures.html). For a wall without a pipe, start with the [model of the same name](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Models/Nus_SinglePhase_2Region.html) in `ConvectionMedia`. The functions below are for other formulas and for your own equations.

| Wall and fluid | Take | Reason |
| --- | --- | --- |
| Tube, turbulent flow of a liquid or a gas | [`Nu_DittusBoelter`](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/InternalFlow/Nu_DittusBoelter.html) | Reynolds number above 10 000; `beta = 0.3` for cooling |
| The same, liquid with a much hotter or colder wall | [`Nu_SiederTate`](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/InternalFlow/Nu_DittusBoelter.html) | Corrects the viscosity at the wall |
| The same, hydrogen or helium at a much hotter wall | [`Nu_McCarthyWolf`](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/InternalFlow/Nu_DittusBoelter.html) | Corrects with the wall temperature |
| Tube, flow that can be laminar or stop | [`Nu_Overall_Local_Developed_Circular`](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/InternalFlow/Nu_Overall_Local_Developed_Circular.html) | Also for rough walls and, if laminar, the inlet |
| Flat channel, laminar | [`Nu_Laminar_Local_Developed_Rectangular`](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/InternalFlow/Nu_Laminar_Local_Developed_Circular.html) | A round tube has about half the value |
| Liquid metal along rods or in a tube | [Liquid metal functions](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/ExternalFlow/LiquidMetal/Nu_Borishanskii.html) | The usual formulas do not hold |
| Gas across a bank of tubes | [`Nu_Grimison_FlowAcrossTubeBanks`](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/ExternalFlow/Nu_Grimison_FlowAcrossTubeBanks.html) | Knows both pitches and the rows |
| Shell with baffles | [`Nu_BellDelaware_BaffledShell`](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/ExternalFlow/Nu_BellDelaware_BaffledShell.html) | Corrects for leaks and bypass |
| Boiling at a wet wall | [`alpha_Chen_TubeFlow`](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/TwoPhase/NucleateBoiling/alpha_Chen_TubeFlow.html) | Convection and bubbles |
| Wall after dryout | [`alpha_GroeneveldDelorme`](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/TwoPhase/PostCHF/alpha_Groeneveld.html) | Steam that carries drops |
| Steam that condenses in a tube | [`alpha_Shah_Condensation`](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/TwoPhase/Condensation/alpha_Shah_Condensation.html) | Pure vapor that flows |
| Steam that condenses on a vertical plate | [`alpha_NusseltTheory_Condensation`](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/TwoPhase/Condensation/alpha_NusseltTheory_Condensation.html) | Pure vapor, film on the wall |
| Critical heat flux, rod bundle | [`EPRI_flux`](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/TwoPhase/CHF/EPRI_flux.html) | Fitted to bundles of water reactors |
| Critical heat flux of water, tube | [`Groeneveld2006LUT`](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Models/Utilities/Groeneveld2006LUT.html) | 1 to 210 bar, 8 mm; switch on the corrections for others |
| Tritium between wall and fluid | [Sherwood numbers](../HeatAndMassTransfer/ClosureRelations/MassTransfer/Functions/SinglePhase/InternalFlow/Sh_Turbulent_Local_Developed_Circular_DittusBoelter.html) | The same idea for substances |

### What fits together

- **In a pipe:** give a Nusselt number to `Nus_turb` and `Nus_lam` of [`Nus_SinglePhase_2Region`](../Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/Nus_SinglePhase_2Region.html), with `Res[i]` and `Prs[i]` of the model as inputs.
- **Boiling along a tube:** [`Alphas_TwoPhase_4Region`](../Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/Alphas_TwoPhase_4Region.html) joins liquid, Chen, and Groeneveld and Delorme after dryout. Give `x_CHF`, the quality at dryout: it does not follow from the heat flux.
- **At a wall without a pipe:** [`ConvectionMedia_singleNode`](../HeatAndMassTransfer/Resistances/Heat/Convection.html) holds the coefficient, with pressure, velocity and size from you.
- **Check the range.** The functions give no message outside it.

### Not in this group

A single tube in cross flow and a plate in a stream have no function here; give their Nusselt number yourself. Flow that only the temperature moves is on the page [free convection](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Models/FreeConvection.html). Radiation is a [heat resistance](../HeatAndMassTransfer/Resistances/Heat/Radiation.html), and friction is with the [loss functions](overview-fittings.html).
