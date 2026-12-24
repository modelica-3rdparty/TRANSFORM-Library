within TRANSFORM.Media.Fluids;
package Sodium
  extends Modelica.Icons.VariantsPackage;
constant Modelica.Media.Interfaces.Types.TwoPhase.FluidConstants[1]
  sodiumConstants(
  each chemicalFormula="Na",
  each structureFormula="Na",
  each casRegistryNumber="7440-23-5",
  each iupacName="sodium",
  each molarMass=0.0229897697,
  each criticalTemperature=2503.7,
  each criticalPressure=25.64e6,
  each criticalMolarVolume=1/219*0.0229897697,
  each normalBoilingPoint=1156,
  each meltingPoint=370.87,
  each triplePointTemperature=370.87,
  each triplePointPressure=1.6e-5,
  each acentricFactor=-0.133,
  each dipoleMoment=0,
  each hasCriticalData=true);
  annotation (Documentation(info="<html>
<p>Liquid sodium in four forms:</p>
<ul>
<li><a href=\"modelica://TRANSFORM.Media.Fluids.Sodium.LinearSodium_pT\">LinearSodium_pT</a>: density linear in temperature and pressure, for loops and natural circulation.</li>
<li><a href=\"modelica://TRANSFORM.Media.Fluids.Sodium.Sodium_simpleLinear\">Sodium_simpleLinear</a>: every property linear in temperature, density without effect of pressure.</li>
<li><a href=\"modelica://TRANSFORM.Media.Fluids.Sodium.Sodium_Incompressible\">Sodium_Incompressible</a>: straight lines fitted to tables.</li>
<li><a href=\"modelica://TRANSFORM.Media.Fluids.Sodium.ConstantPropertyLiquidSodium\">ConstantPropertyLiquidSodium</a>: constant properties.</li>
</ul>
</html>"));
end Sodium;
