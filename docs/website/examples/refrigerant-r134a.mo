model AroundBoiling "R134a at 8 bar, half a kelvin below and above its boiling point"
  package Medium = TRANSFORM.Media.Fluids.R134a.R134a_ph;
  parameter Modelica.Units.SI.Pressure p=8e5;
  parameter Modelica.Units.SI.Temperature T_sat=Medium.saturationTemperature(p);
  Medium.ThermodynamicState liquid=Medium.setState_pT(p, T_sat - 0.5);
  Medium.ThermodynamicState vapor=Medium.setState_pT(p, T_sat + 0.5);
  Modelica.Units.SI.Density d[2]={Medium.density(liquid),Medium.density(vapor)};
  Modelica.Units.SI.SpecificEnthalpy dh=Medium.specificEnthalpy(vapor) - Medium.specificEnthalpy(liquid);
end AroundBoiling;
