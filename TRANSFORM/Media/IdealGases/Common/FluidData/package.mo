within TRANSFORM.Media.IdealGases.Common;
package FluidData
  extends Modelica.Icons.Package;

  import Modelica.Media.Interfaces.PartialMixtureMedium;
  import Modelica.Media.IdealGases.Common.SingleGasesData;
    constant Modelica.Media.Interfaces.Types.IdealGas.FluidConstants Xe(
                       chemicalFormula =        "Xe",
                       iupacName =              "unknown",
                       structureFormula =       "unknown",
                       casRegistryNumber =      "7440-63-3",
                       meltingPoint =           161.40,
                       normalBoilingPoint =     165.051,
                       criticalTemperature =    289.733,
                       criticalPressure =         5.842e6,
                       criticalMolarVolume =     1/8400,
                       acentricFactor =           0.00363,
                       dipoleMoment =             0.0,
                       molarMass =              SingleGasesData.Xe.MM,
                       hasDipoleMoment =       true,
                       hasIdealGasHeatCapacity=true,
                       hasCriticalData =       true,
                       hasAcentricFactor =     true);
  annotation (Documentation(info="<html>
<p>Constants of gases that the data of the Modelica Standard Library do not include: xenon, with its critical point, melting and boiling points and acentric factor. The mixture <a href=\"modelica://TRANSFORM.Media.IdealGases.MixtureGases.HeXe\">HeXe</a> uses them for viscosity and conductivity.</p>
</html>"));
end FluidData;
