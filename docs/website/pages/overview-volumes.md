---
title: Choosing a volume, a tank or a vessel
class: TRANSFORM.Fluid.Volumes
kind: package
group: Volumes
summary: This group holds vessels that store fluid and energy, from a mixed volume to a pressurizer and a condenser. They differ in what stands above the liquid and in how many temperatures the fluid has.
---
## Choosing

**Start with `SimpleVolume`** if the vessel is full of one mixed fluid, and with `ExpansionTank` if it has a level under air or gas.

| Case | Take | Reason |
| --- | --- | --- |
| Vessel full of liquid or gas, header | [`SimpleVolume`](../Fluid/Volumes/SimpleVolume.html), `MixingVolume` | One temperature; ports differ by the static head |
| Liquid under air or gas | [`ExpansionTank`](../Fluid/Volumes/ExpansionTank.html), or `Tank` for ports at any height and other shapes | You give the pressure at the surface |
| Water under steam, fast changes | [`Pressurizer`](../Fluid/Volumes/Pressurizer.html) | Two temperatures, spray and heaters |
| The same, slow changes | [`Pressurizer_Simple`](../Fluid/Volumes/Pressurizer.html) | Always at the boiling point, few inputs |
| Boiler with risers and downcomers | [`BoilerDrum`](../Fluid/Volumes/BoilerDrum.html) | Has a port for each of them |
| Steam that heats feedwater in a vessel | [`Deaerator`](../Fluid/Volumes/Deaerator.html) | Water leaves at the boiling point |
| Condenser, pressure known | [`IdealCondenser`](../Fluid/Volumes/IdealCondenser.html) | Condenses all steam at that pressure |
| Condenser, pressure wanted | [`Condenser2`](../Fluid/Volumes/Condenser.html), `Condenser` | You give `alphaInt_WExt`, steam to tube. `Condenser` if the heat stored in the coolant matters |
| Separator in a steam line | [`MoistureSeparator`](../Fluid/Volumes/Separator.html) | You give the efficiency; start with wet steam |
| Storage with hot liquid above cold | [`Thermocline`](../Fluid/Volumes/Thermocline.html) | Two zones with a sharp boundary |

### What fits together

- **Ports:** nearly all volumes give a pressure. Connect them to parts that give a flow: a valve, a pump, a resistance or `port_b` of a [pipe](../Fluid/Pipes/GenericPipe_MultiTransferSurface.html). Two volumes need a resistance between them.
- **Exceptions:** `Thermocline` sets the flow and needs a pressure at both ends. `port_Liquid` of `MoistureSeparator` gives a flow too, and so does the drain of `IdealCondenser` with `set_m_flow = true`.
- **Shape:** each vessel has its own set of [shapes](overview-closures.html). `Pressurizer` also needs a choice for every closure model.
- **Medium:** steam and water need one with both phases, such as `Modelica.Media.Water.StandardWater`.
- **Wall:** `BoilerDrum`, `Deaerator` and `Pressurizer_withWall` contain one; give the first two its density and heat capacity. `SimpleVolume`, `MixingVolume` and `ExpansionTank` take a [wall](../HeatAndMassTransfer/Volumes/SimpleWall.html) at their heat port, with `use_HeatPort = true`.
- `Pressurizer` and `IdealCondenser` need a component `system` of `Modelica.Fluid.System` beside `systemTF`.

### Not in this group

A vessel in which a temperature front travels is a [pipe](../Fluid/Pipes/GenericPipe_MultiTransferSurface.html) with many volumes. Heat between two fluids is calculated by the [heat exchangers](overview-exchangers.html). `Condenserold` and `Deaeratorold` are for old models.
