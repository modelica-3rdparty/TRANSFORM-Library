within TRANSFORM.Examples.SupercriticalCO2.Examples;
model Properties_CO2_Test "Generate data for external plot file"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.CarbonDioxide.CarbonDioxide_ph;
  Medium.BaseProperties mediums[4](h(start=Medium.specificEnthalpy(Medium.setState_pT(ps.k, Ts.offset))));
  SI.DynamicViscosity etas[4] = Medium.dynamicViscosity(mediums.state);
  SI.ThermalConductivity lambdas[4] = Medium.thermalConductivity(mediums.state);
  SI.SpecificHeatCapacity cps[4]=Medium.specificHeatCapacityCp(mediums.state);
  Modelica.Blocks.Sources.Constant ps[4](k={7.377,7.5,7.7,8}*1e6)
    annotation (Placement(transformation(extent={{-80,40},{-60,60}})));
  Modelica.Blocks.Sources.Ramp Ts[4](
    each height=10,
    each duration=1,
    each offset=25 + 273.15)
    annotation (Placement(transformation(extent={{-40,40},{-20,60}})));
equation
  mediums.p =ps.y;
  mediums.h = Medium.specificEnthalpy(Medium.setState_pT(ps.y, Ts.y));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    __Dymola_Commands(file="../../../Dymola/plotsco2.mos" "plotsco2"),
    experiment(__Dymola_Algorithm="Esdirk45a"));
end Properties_CO2_Test;
