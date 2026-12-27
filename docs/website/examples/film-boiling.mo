model DriedOutWall "Wall temperature of a tube after dryout"
  import Modelica.Units.SI;
  package Medium = Modelica.Media.Water.StandardWater;
  function film = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_GroeneveldDelorme(
    redeclare package Medium = Medium);
  parameter SI.Pressure p=70e5 "Pressure";
  parameter Real G(unit="kg/(m2.s)")=1000 "Mass flux";
  parameter SI.Length D=0.01 "Diameter";
  parameter SI.HeatFlux q=5e5 "Heat flux of the wall";
  parameter Real x=0.7 "Steam quality";
  TRANSFORM.Media.BaseProperties2Phase water(redeclare package Medium = Medium,
    state=Medium.setState_ph(p, (1 - x)*Medium.bubbleEnthalpy(Medium.setSat_p(p))
      + x*Medium.dewEnthalpy(Medium.setSat_p(p)))) "Properties at saturation";
  SI.Temperature T_wall(start=800) "Wall temperature";
  SI.CoefficientOfHeatTransfer alpha "Coefficient after dryout";
equation
  alpha = film(
    D_hyd=D, G=G, x=x, p=p, T_wall=T_wall, T_sat=water.sat.Tsat,
    rho_lsat=water.rho_lsat, rho_vsat=water.rho_vsat, mu_vsat=water.mu_vsat,
    lambda_vsat=water.lambda_vsat, cp_vsat=water.cp_vsat,
    h_lsat=water.h_lsat, h_vsat=water.h_vsat);
  q = alpha*(T_wall - water.sat.Tsat);
  annotation(experiment(StopTime=1));
end DriedOutWall;
