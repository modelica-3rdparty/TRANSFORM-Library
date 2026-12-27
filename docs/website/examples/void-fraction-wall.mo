model SteamAtTheWall "Void fraction at a heated wall, at a thermodynamic quality of -0.01"
  package Medium = Modelica.Media.Water.StandardWater;
  import F = TRANSFORM.Fluid.ClosureRelations.VoidFraction.Functions;
  parameter SI.Pressure p=6.84e6;
  parameter SI.HeatFlux q=1.13e6 "Heat flux at the wall";
  parameter Real G(unit="kg/(m2.s)")=961 "Mass flux";
  parameter SI.Length D=0.012 "Inner diameter";
  parameter Real x_th=-0.01 "(h - h_l)/(h_v - h_l) of the volume";
  Medium.SaturationProperties sat=Medium.setSat_p(p);
  Medium.ThermodynamicState liquid=Medium.setBubbleState(sat);
  Real x=F.x_SubcooledBoiling(x_th, q, G, D, Medium.thermalConductivity(liquid),
    Medium.specificHeatCapacityCp(liquid), Medium.dewEnthalpy(sat) - Medium.bubbleEnthalpy(sat));
  Real alpha=F.alphaV_DriftFlux(x, G, Medium.bubbleDensity(sat), Medium.dewDensity(sat),
    Medium.surfaceTension(sat)) "Void fraction";
  import Modelica.Units.SI;
end SteamAtTheWall;
