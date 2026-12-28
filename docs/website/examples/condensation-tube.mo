model SteamInTube "Wet steam at 10 bar condenses in a tube of 20 mm; superheated steam at the same wall"
  package Medium = Modelica.Media.Water.StandardWater;
  package F = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation;
  parameter Modelica.Units.SI.Pressure p=10e5;
  parameter Modelica.Units.SI.Temperature T_wall=443.15;
  parameter Real G(unit="kg/(m2.s)")=150 "Mass flux";
  parameter Real x=0.5 "Steam quality";
  Medium.SaturationProperties sat=Medium.setSat_p(p);
  Medium.ThermodynamicState liquid=Medium.setBubbleState(sat);
  Real p_reduced=p/Medium.fluidConstants[1].criticalPressure;
  Modelica.Units.SI.CoefficientOfHeatTransfer alpha=F.alpha_Shah_Condensation(
    D=0.02, G=G, x=x, p_reduced=p_reduced,
    mu_fsat=Medium.dynamicViscosity(liquid), lambda_fsat=Medium.thermalConductivity(liquid), cp_fsat=Medium.specificHeatCapacityCp(liquid));
  Modelica.Units.SI.HeatFlux q=alpha*(sat.Tsat - T_wall);
  Modelica.Units.SI.CoefficientOfHeatTransfer alpha_superheated=F.alpha_CondensingWall(
    alpha=300, alpha_condensation=20000, alpha_vapor=300,
    T_fluid=sat.Tsat + 50, T_sat=sat.Tsat, T_wall=T_wall, p_reduced=p_reduced) "Steam 50 K above saturation, given coefficients";
end SteamInTube;
