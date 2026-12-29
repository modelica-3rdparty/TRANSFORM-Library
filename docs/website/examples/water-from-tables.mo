model IdealTurbine "Steam at 100 bar and 500 degC expands to 0.05 bar without losses"
  package Medium = TRANSFORM.Media.Fluids.Water.Water_ph;
  parameter Modelica.Units.SI.Pressure p_in=100e5;
  parameter Modelica.Units.SI.Pressure p_out=0.05e5;
  parameter Modelica.Units.SI.Temperature T_in=773.15;
  Medium.ThermodynamicState inlet=Medium.setState_pT(p_in, T_in);
  Medium.SaturationProperties sat=Medium.setSat_p(p_out);
  Modelica.Units.SI.SpecificEnthalpy h_out=Medium.isentropicEnthalpy(p_out, inlet);
  Modelica.Units.SI.SpecificEnthalpy w=Medium.specificEnthalpy(inlet) - h_out "Work";
  Real x=(h_out - Medium.bubbleEnthalpy(sat))/(Medium.dewEnthalpy(sat) - Medium.bubbleEnthalpy(sat)) "Steam quality at the outlet";
end IdealTurbine;
