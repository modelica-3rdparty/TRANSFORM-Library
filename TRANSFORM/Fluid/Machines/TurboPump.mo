within TRANSFORM.Fluid.Machines;
model TurboPump "Shaft-driven four-quadrant pump model with Suter curves"

  extends BaseClasses.PartialTurboPump;
  SI.Angle theta "Suter angle, pi + atan2(v, alpha)";
  SItf.NonDim v(start=V_flow_start/V_flow_nominal) "Relative flow V_flow_a/V_flow_nominal";
  SItf.NonDim alpha "Relative speed omega/omega_nominal";
  SItf.NonDim h "Relative head head/head_nominal";
  SItf.NonDim beta "Relative torque tau/tau_nominal";
  SItf.NonDim alpha2v2 "Sum of squares alpha^2 + v^2";
  SItf.NonDim gamma "Density ratio d_a/d_nominal";
  SI.Angle a_tan "Angle atan2(v, alpha)";
  final parameter SI.Torque tau_nominal = Modelica.Constants.g_n*d_nominal*head_nominal*V_flow_nominal/(eta_nominal*omega_nominal) "Rated shaft torque";
  parameter SI.Efficiency eta_nominal = 0.8 "Rated efficiency";
  SItf.NonDim eta_actual
    "Hydraulic power V_flow_a*dp over shaft power, 0 at zero shaft power, negative where the two differ in sign";
  SItf.NonDim eta_curve
    "The same from the curves, 0 at zero shaft power";
  Integer region "Octant of the operating point";

  Modelica.Blocks.Tables.CombiTable1Dv h_table(
    table=nonDimCurve.table_h,
    smoothness=Modelica.Blocks.Types.Smoothness.MonotoneContinuousDerivative1,
    extrapolation=Modelica.Blocks.Types.Extrapolation.Periodic) "Head table over theta"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Tables.CombiTable1Dv beta_table(
    table=nonDimCurve.table_beta,
    smoothness=Modelica.Blocks.Types.Smoothness.ContinuousDerivative,
    extrapolation=Modelica.Blocks.Types.Extrapolation.Periodic) "Torque table over theta"
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));

  replaceable model NonDimCurve =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.Radial           constrainedby
    TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.PartialNonDimCurve "Four-quadrant set in the Suter form, by default that of a radial pump" annotation(choicesAllMatching=true);

    NonDimCurve nonDimCurve "Four-quadrant set in the Suter form";

protected
  Modelica.Blocks.Sources.RealExpression theta_tables(y=theta)
    "Angle theta, the input of both tables"
    annotation (Placement(transformation(extent={{-50,-25},{-30,-5}})));

equation

a_tan = Modelica.Math.atan2(v,alpha);

theta = Modelica.Constants.pi + a_tan;
alpha2v2 = alpha^2+v^2;

v = V_flow_a/V_flow_nominal;
alpha = omega/omega_nominal;

h = head/head_nominal;

h = alpha2v2*h_table.y[1]/nonDimCurve.hCCF;

beta = tau/tau_nominal;

beta = alpha2v2*gamma*beta_table.y[1]/nonDimCurve.tCCF;

gamma = d_a/d_nominal;

// Efficiencies, outputs only: finite at zero speed or zero torque (a locked rotor)
eta_actual = noEvent(if abs(alpha*beta) > Modelica.Constants.eps then V_flow_a*dp/(tau*omega) else 0);
eta_curve = noEvent(if abs(alpha*beta) > Modelica.Constants.eps then v*h*gamma*eta_nominal/(alpha*beta) else 0);

// 1e-6: the rated point (v = alpha) and zero flow lie beside the line between two octants, not on it, where the
// number would change at every step
region = min(8, integer(mod(a_tan*4/Modelica.Constants.pi + 1e-6, 8)) + 1);

  connect(theta_tables.y, h_table.u[1])
    annotation (Line(points={{-29,-15},{-20,-15},{-20,0},{-12,0}}, color={0,0,127}));
  connect(theta_tables.y, beta_table.u[1])
    annotation (Line(points={{-29,-15},{-20,-15},{-20,-30},{-12,-30}}, color={0,0,127}));

    annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>A shaft-driven pump whose head and torque come from a published four-quadrant set in the Suter form: one table each over a single angle (<code>NonDimCurve</code>). <code>TurboPump_homologouscurves</code> takes the same data as homologous curves. The nominal values, the volume, the optional ports and the behavior at zero flow are described in <code>BaseClasses.PartialPump_Simple</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The flow is nearly incompressible: the pressure rise and the torque scale with the density at <code>port_a</code>. A gas at a large pressure ratio needs a compressor model.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Set <code>dp_nominal</code>, <code>m_flow_nominal</code> and <code>d_nominal</code>: by default they follow the start values, so a new start value would change the pump.</li>
<li>Choose the set whose specific speed is nearest to the pump's.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Machines/TurboPump.html\">Pump with four-quadrant curves on a shaft</a> (web page).</p>
</html>"));
end TurboPump;
