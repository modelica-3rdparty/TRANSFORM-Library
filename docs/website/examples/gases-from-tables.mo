model LiquidNitrogen "Boiling liquid nitrogen at 1 atm evaporates and warms up to 20 degC"
  package Medium = TRANSFORM.Media.Fluids.Nitrogen.Nitrogen_ph;
  parameter Modelica.Units.SI.Pressure p=101325;
  parameter Modelica.Units.SI.Temperature T_room=293.15;
  Medium.SaturationProperties sat=Medium.setSat_p(p);
  Modelica.Units.SI.Temperature T_boil=sat.Tsat "Boiling temperature";
  Modelica.Units.SI.SpecificEnthalpy q_boil=Medium.dewEnthalpy(sat) - Medium.bubbleEnthalpy(sat) "Heat that evaporates it";
  Modelica.Units.SI.SpecificEnthalpy q=Medium.specificEnthalpy(Medium.setState_pT(p, T_room)) - Medium.bubbleEnthalpy(sat) "Heat up to room temperature";
  Real growth=Medium.bubbleDensity(sat)/Medium.density(Medium.setState_pT(p, T_room)) "Volume of the gas over that of the liquid";
end LiquidNitrogen;
