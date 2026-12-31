model MyFinnedTubeBank "Air at 1 bar and 300 K across staggered tubes with round fins"
  package Medium = Modelica.Media.Air.DryAirNasa;
  import Nu_bank =
    TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.Nu_BriggsYoung_FlowAcrossFinnedTubeBanks;
  parameter Modelica.Units.SI.Length D=0.0254 "Tube diameter without fins";
  parameter Modelica.Units.SI.Velocity v=3 "Velocity in front of the bank";

  Medium.ThermodynamicState state=Medium.setState_pT(1e5, 300);
  Modelica.Units.SI.ReynoldsNumber Re=Medium.density(state)*v*D/Medium.dynamicViscosity(state);
  Modelica.Units.SI.PrandtlNumber Pr=Medium.prandtlNumber(state);
  Modelica.Units.SI.NusseltNumber Nu=Nu_bank(
    Re=Re, Pr=Pr, D=D, D_fin=0.0572, th_fin=0.0004, pitch_fin=0.0023, S_T=0.060, S_L=0.052);
  Modelica.Units.SI.CoefficientOfHeatTransfer alpha_fin=Nu*Medium.thermalConductivity(state)/D
    "On the fins and the open tube";

  TRANSFORM.HeatAndMassTransfer.FinEfficiency.RectangleAnnular fin(
    alpha=alpha_fin, lambda=200, r_inner=D/2, r_outer=0.0286, th=0.0004, pitch=0.0023);
  Modelica.Units.SI.CoefficientOfHeatTransfer alpha=alpha_fin*fin.eta_overall*fin.surfaceArea_total/fin.surfaceArea_pitch
    "For the outside of the tube without fins";
end MyFinnedTubeBank;
