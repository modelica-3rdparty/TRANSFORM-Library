---
title: Choosing models for a reactor core
class: TRANSFORM.Nuclear
kind: package
group: Nuclear
summary: This group holds point kinetics, fuel rods, core channels, fission products and tritium, and simple dose calculations. The main question is whether the fuel stays in place or flows.
---
## Choosing

**Start with `Regions_3`** for a core with fuel rods: it contains channel, rods and kinetics. For fuel that flows, start with a pipe and `PointKinetics_L1_atomBased_external`.

| Case | Take | Reason |
| --- | --- | --- |
| Core with fuel rods and coolant, with feedback | [`Regions_3`](../Nuclear/CoreSubchannels/Regions_3.html) | `Regions_2` without a gap, `Regions_1` for bare fuel |
| Fuel rod alone, power given | [`Regions_3_FD2DCyl`](../Nuclear/FuelModels/Regions_3_FD2DCyl.html) | Fuel, gap and cladding |
| Electric heater rod | [`Regions_1_FD2DCyl`](../Nuclear/FuelModels/Regions_3_FD2DCyl.html) | One material |
| Reactor power, fuel in place | [`PointKinetics_L1_powerBased`](../Nuclear/ReactorKinetics/PointKinetics_L1_powerBased.html) | Balances precursors and decay heat itself |
| Reactor power, fuel that flows | [`PointKinetics_L1_atomBased_external`](../Nuclear/ReactorKinetics/PointKinetics_L1_powerBased.html) | The fluid carries the precursors |
| Burnup, long lists of isotopes | [`PointKinetics_L1_powerBased_sparseMatrix`](../Nuclear/ReactorKinetics/SparseMatrix/PointKinetics_L1_powerBased_sparseMatrix.html) | Flux from the atoms; you give the change of reactivity |
| Xenon beside solid fuel | [`FissionProducts`](../Nuclear/ReactorKinetics/Reactivity/FissionProducts.html) | Already contained in the point kinetics |
| Tritium and fission products in a salt | [`FissionProducts_externalBalance_withTritium`](../Nuclear/ReactorKinetics/Reactivity/FissionProducts_externalBalance_withTritium.html) | Sources for the volumes of the fluid |
| Power split along a rod | [`GenericPowerProfile`](../Nuclear/PowerProfiles/GenericPowerProfile.html) | Fixed shares of a total |
| Dose from a gamma source | [`Dose_GammaPointSource`](../Nuclear/DoseCalculations/Dose_GammaPointSource.html) | Other models for tissue and beams |

### What fits together

- **Core channel:** a [geometry](../Nuclear/ClosureRelations/Geometry/Models/CoreSubchannels/Assembly.html), `Assembly`, `SquareSubChannel` or `TriangularSubChannel`, one material for each region, such as [`UO2` and `ZrNb_E125`](../Media/Solids/UO2.html) with a gas for the gap, the reference temperatures of the feedback, and a heat transfer model. The default, `Ideal`, leaves out the film. The fluid ports are those of a [pipe](../Fluid/Pipes/GenericPipe_MultiTransferSurface.html).
- **Data of the kinetics:** six groups of delayed neutrons are the default. Decay heat and fission products are off; choose `Data_DH` for a shutdown and `Data_FP` for xenon. With flowing fuel, `Data_FP` gives the decay heat too.
- **Fuel that flows:** name the precursors in the medium with `extraPropertiesNames`. The kinetics give the sources `mC_gens` and `Qs`; enter them in [`InternalTraceGen` and `InternalHeatGen`](../Fluid/ClosureRelations/InternalVolumeHeatGeneration/Models/DistributedVolume_1D/GenericHeatGeneration.html) of the pipe. Give the kinetics `mCs` and `Vs` of the pipe, and let the precursors decay in the rest of the circuit.
- **Control rods:** a [controller](../Controls/LimPID.html) or a table that moves `rho_input`, a plain fraction: 100 pcm is 0.001.

### Not in this group

There is no neutron transport and no power shape that changes by itself: one power stands for the whole core. Formulas for the critical heat flux are among the [correlations](overview-correlations.html).
