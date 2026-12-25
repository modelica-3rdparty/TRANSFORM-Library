within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.Lumped;
partial model PartialHeatTransfer_setT "Base heat transfer model without a transfer equation"
  extends TRANSFORM.Fluid.Interfaces.Records.Medium_fluidInternal;
  parameter Real nParallel=1 "# of parallel components" annotation(Dialog(tab="Internal Interface"));
  parameter Integer flagIdeal = 0 "= 1 if the wall is at the fluid state, else 0" annotation (Dialog(tab="Internal Interface"));
  parameter Integer nSurfaces=1 "# of heat transfer surfaces"
  annotation (Dialog(tab="Internal Interface"));
  input Medium.ThermodynamicState state
    "Thermodynamic state of fluid"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Velocity v "Fluid velocity"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Diameter dimension
    "Characteristic dimension (e.g. hydraulic diameter)"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Area crossArea "Cross sectional flow area"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Area surfaceAreas[nSurfaces] "Surface area for heat transfer"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  parameter SI.ReynoldsNumber Re_lam(max=Re_turb) = 2300 "Laminar transition Reynolds number" annotation(Dialog(tab="Advanced"));
  parameter SI.ReynoldsNumber Re_turb(min=Re_lam) = 4000 "Turbulent transition Reynolds number" annotation(Dialog(tab="Advanced"));
  parameter SItf.NonDim CF=1.0 "Correction factor on the convective heat flow rate" annotation(Dialog(tab=
          "Advanced"));
  parameter SItf.NonDim CFs[nSurfaces]=fill(
      CF,
      nSurfaces) "Correction factor per surface, if non-uniform"  annotation(Dialog(tab=
          "Advanced"));
//   parameter Boolean use_T_film=false
//     "=true for T_film = 0.5*(T_wall + T_fluid) else T_fluid"                                         annotation(Dialog(tab=
//           "Advanced"));
  SI.Temperature T_fluid=Medium.temperature(state) "Fluid temperature";
  SI.Temperature Ts_wall[nSurfaces]=heatPorts.T "Wall temperature";
//   SI.Temperature T_film=if use_T_film then 0.5*(T_wall + T_fluid) else T_fluid
//     "Film temperature";
//   Medium.ThermodynamicState state_film=
//       Medium.setState_pTX(
//       Medium.pressure(state),
//       T_film,
//       Medium.X_default) "Film state";  //Medium.X_default should be at leaste Medium.massFraction(state) but this doesn't seem to exist
  SI.MassFlowRate m_flow "Fluid mass flow rate";
  //SI.Velocity v_film "Velocity with properties evaluated at film temperature";
  SI.ReynoldsNumber Re "Reynolds number";
//   SI.ReynoldsNumber Re_film
//     "Reynolds number with properties evaluated at film temperature";
  SI.PrandtlNumber Pr "Prandtl number";
//   SI.PrandtlNumber Pr_film
//     "Prandtl number with properties evaluated at film temperature";
  SI.CoefficientOfHeatTransfer alphas[nSurfaces] "Coefficient of heat transfer";
  SI.NusseltNumber Nus[nSurfaces] "Nusselt number";
  SI.HeatFlowRate Q_flows[nSurfaces]=heatPorts.Q_flow/nParallel "Heat flow rate into the fluid, one parallel component";
  HeatAndMassTransfer.Interfaces.HeatPort_Flow heatPorts[nSurfaces] "Heat ports at the wall" annotation (
     Placement(transformation(extent={{90,-10},{110,10}}), iconTransformation(
          extent={{90,-10},{110,10}})));
protected
  final parameter SI.ReynoldsNumber Re_center = 0.5*(Re_lam + Re_turb) "Re smoothing transition center";
  final parameter SI.ReynoldsNumber Re_width = Re_turb - Re_center "Re smoothing transition width";
  annotation (
    defaultComponentName="heatTransfer",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={Bitmap(extent={{
              -124,-100},{124,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/HeatTransfer_alphas.jpg")}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the heat transfer models between a volume with one state and its walls: the fluid state, the size of the volume and one heat port for each wall surface. It has no relation between the heat flow and the temperatures.</p>
<h4>Use</h4>
<ul>
<li>A class that extends this one gives <code>m_flow</code>, <code>Re</code>, <code>Pr</code>, <code>alphas</code>, <code>Nus</code> and, for each surface, one relation between <code>Q_flows</code>, <code>Ts_wall</code> and <code>T_fluid</code>. <code>PartialHeatTransfer_setQ_flows</code> already has the relation for convection.</li>
<li><code>Q_flows</code> is positive into the fluid and is that of one parallel component; the heat flow rate of <code>heatPorts</code> is that of all of them.</li>
<li><code>CF</code> and <code>CFs</code> act only where the class that extends this one uses them.</li>
</ul>
</html>"));
end PartialHeatTransfer_setT;
