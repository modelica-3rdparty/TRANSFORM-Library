---
title: Choosing a fluid or a solid material
class: TRANSFORM.Media
kind: package
group: Fluids and solids
summary: This group holds the properties of fluids and solids that the Modelica Standard Library lacks. A fluid is the Medium of pipes and volumes, a solid the Material of walls and rods.
---
## Choosing

**For water start with `Modelica.Media.Water.StandardWater`** or, in OpenModelica, with [`Water_ph`](../Media/Fluids/Water/Water_ph.html), for air and other gases with the packages of `Modelica.Media`. For everything else take a package from the table.

| Case | Take | Reason |
| --- | --- | --- |
| Primary or fuel salt of a reactor | [`LinearFLiBe_pT`](../Media/Fluids/FLiBe/LinearFLiBe_pT.html) and others | Clean, with uranium, with thorium |
| Solar salt, chloride salt | [`LinearNaNO3KNO3_6040mass_pT`](../Media/Fluids/NaNO3KNO3/LinearNaNO3KNO3_6040mass_pT.html) and others | For storage and loops |
| Sodium, NaK, lead-lithium | [`LinearSodium_pT`](../Media/Fluids/Sodium/LinearSodium_pT.html) and others | `LinearSodium_pT`, `LinearNaK_22_78_pT` for natural circulation |
| Thermal oil, glycol with water | [`LinearTherminol66_A_250C`](../Media/Fluids/Therminol_66/LinearTherminol66_A_250C.html) and others | Set `reference_T` to your mean temperature |
| Liquid water near 15.5 MPa, short run time | [`LinearWaterHot_pT`](../Media/Fluids/Water/LinearWaterHot_pT.html) | Only for some ten kelvin around 550 K |
| Water and steam, short run time in OpenModelica | [`Water_ph`](../Media/Fluids/Water/Water_ph.html) | Liquid, steam and above the critical point, up to 1000 bar and about 2000 °C |
| Refrigerant R134a | [`R134a_ph`](../Media/Fluids/R134a/R134a_ph.html) | Boils and condenses; walls may pass the boiling point |
| Helium with xenon | [`HeXe`](../Media/IdealGases/MixtureGases/HeXe.html) | Set `reference_X`; the default is half of each by mass |
| Carbon dioxide | [`CarbonDioxide_ph`](../Media/Fluids/CarbonDioxide/CarbonDioxide_ph.html) | Gas, liquid and above the critical point, 0.5 to 400 bar |
| Helium | [`Helium_ph`](../Media/Fluids/Helium/Helium_ph.html) | Gas, liquid from 2.2 K and above the critical point, 0.1 to 400 bar |
| Nitrogen | [`Nitrogen_ph`](../Media/Fluids/Nitrogen/Nitrogen_ph.html) | Gas, liquid and above the critical point, 0.2 to 400 bar |
| Hydrogen, gas at room temperature and above | [`Hydrogen_ph`](../Media/Fluids/Hydrogen/Hydrogen_ph.html) | 0.1 to 400 bar, up to about 1050 K |
| Hydrogen from a storage tank for the liquid | [`ParaHydrogen_ph`](../Media/Fluids/ParaHydrogen/ParaHydrogen_ph.html) | 0.1 to 400 bar, up to about 1050 K |
| One of these outside its range | [CoolProp packages](../Media/IdealGases/MixtureGases/HeXe.html) | Need the library ExternalMedia |
| Steel or nickel alloy | [`SS316`](../Media/Solids/SS316.html) and others | `SS316_TRACE` for fast changes of temperature |
| Fuel and cladding | [`UO2`](../Media/Solids/UO2.html), `ZrNb_E125` | Not irradiated |
| Graphite, copper, insulation, gas in a gap | [Other solids](../Media/Solids/Tungsten.html) | Table of values on the page |
| Constant properties, first estimate | [`Lambda_20_d_7990_cp_500`](../Media/Solids/CustomSolids/Lambda_20_d_7990_cp_500.html) and others | The name holds the values |

### What fits together

- **`Linear...` fluids** are for a liquid that never boils. They have no message below the melting point. Use the flow and heat transfer models for a single phase.
- **Boiling** needs a medium with both phases: `StandardWater`, [`Water_ph`](../Media/Fluids/Water/Water_ph.html) or [`R134a_ph`](../Media/Fluids/R134a/R134a_ph.html).
- **One medium for each circuit.** Connected fluid components need the same package. The two sides of a [heat exchanger](../HeatExchangers/GenericDistributed_HX.html) may differ.
- **Solids** go into `Material` of [`Conduction_1D`](../HeatAndMassTransfer/DiscretizedModels/Conduction_1D.html), walls and pipes with walls.
- **Tritium and other substances** are added to a fluid with `extraPropertiesNames`. Solubility and diffusion are on [a page of their own](../Media/ClosureModels/HenrysLawCoefficient/Models/ExponentialTemperature.html).

### Not in this group

A fluid or solid of your own: extend one of the [building blocks](../Media/BaseProperties1Phase.html); for constant properties see [constant solids](../Media/Solids/CustomSolids/Lambda_20_d_7990_cp_500.html). Refrigerants and mixtures that boil are not here.
