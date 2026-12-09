within TRANSFORM.Fluid.Machines;
model TurboPump

  extends BaseClasses.PartialTurboPump;
  SI.Angle theta;
  SItf.NonDim v(start=V_flow_start/V_flow_nominal);
  SItf.NonDim alpha;
  SItf.NonDim h;
  SItf.NonDim beta;
  SItf.NonDim alpha2v2;
  SItf.NonDim gamma;
  SI.Angle a_tan;
  final parameter SI.Torque tau_nominal = Modelica.Constants.g_n*d_nominal*head_nominal*V_flow_nominal/(eta_nominal*omega_nominal) "Rated or design torque";
  parameter SI.Efficiency eta_nominal = 0.8 "Rated or design efficiency";
  SI.Efficiency eta_actual
    "Efficiency V_flow_a*dp/(tau*omega), an output only; 0 at zero shaft power";
  SI.Efficiency eta_curve
    "Efficiency from the curves, an output only; 0 at zero shaft power";
  Integer region;

  Modelica.Blocks.Tables.CombiTable1Dv h_table(
    table=nonDimCurve.table_h,
    smoothness=Modelica.Blocks.Types.Smoothness.MonotoneContinuousDerivative1,
    extrapolation=Modelica.Blocks.Types.Extrapolation.Periodic)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Tables.CombiTable1Dv beta_table(
    table=nonDimCurve.table_beta,
    smoothness=Modelica.Blocks.Types.Smoothness.ContinuousDerivative,
    extrapolation=Modelica.Blocks.Types.Extrapolation.Periodic)
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));

  replaceable model NonDimCurve =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.Radial           constrainedby
    TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.PartialNonDimCurve                                                                                                        annotation(choicesAllMatching=true);

    NonDimCurve nonDimCurve;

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

h/alpha2v2 = h_table.y[1]/nonDimCurve.hCCF;

beta = tau/tau_nominal;

beta/alpha2v2 = gamma*beta_table.y[1]/nonDimCurve.tCCF;

gamma = d_a/d_nominal;

// Efficiencies, outputs only: finite at zero speed or zero torque (a locked rotor)
eta_actual = noEvent(if abs(alpha*beta) > Modelica.Constants.eps then V_flow_a*dp/(tau*omega) else 0);
eta_curve = noEvent(if abs(alpha*beta) > Modelica.Constants.eps then v*h*gamma*eta_nominal/(alpha*beta) else 0);

region = integer(a_tan*4/Modelica.Constants.pi)+1;

  connect(theta_tables.y, h_table.u[1])
    annotation (Line(points={{-29,-15},{-20,-15},{-20,0},{-12,0}}, color={0,0,127}));
  connect(theta_tables.y, beta_table.u[1])
    annotation (Line(points={{-29,-15},{-20,-15},{-20,-30},{-12,-30}}, color={0,0,127}));

    annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The characteristic curves assume nearly incompressible flow through the pump: the pressure rise and the torque scale with the density at port_a (the inlet in forward flow). A large pressure ratio needs a compressor model.</p>
<p>By default (<code>V = 0</code>) the pump holds no fluid. Below <code>m_flow_small</code> (by default 1 % of <code>m_flow_nominal</code>) its enthalpy rise is then regularized, so that zero flow or zero speed does not stop a simulation; the outlet temperature there is not physical, and <code>W_lost</code> reports the shaft power not given to the fluid. With <code>m_flow_small = 0</code>, or without <code>m_flow_nominal</code>, nothing is regularized and the pump cannot pass exactly zero flow without <code>V &gt; 0</code>. Set <code>V</code> to the pump's fluid volume when the flow can stop or reverse and that energy matters; the fluid then takes all the shaft power and <code>W_lost</code> is 0.</p>
<p>The efficiencies are outputs: <code>eta_is</code> is reported as 0 where |<code>dh</code>| &le; <code>dh_small</code>, and <code>eta_actual</code> and <code>eta_curve</code> as 0 at zero shaft power, so a locked rotor (zero speed) with flow through it runs.</p>
<p>Optional ports, all off by default: a heat port (<code>use_HeatPort</code>), a trace-substance port (<code>use_TraceMassPort</code>) and extra fluid ports at the fluid held in the pump (<code>use_FluidPorts</code>, which needs <code>V &gt; 0</code>). Without a volume the heat and trace substances go into the fluid leaving and are regularized below <code>m_flow_small</code>; <code>Q_lost</code> and <code>mC_lost</code> report what the flow does not carry. They are described in <code>BaseClasses.PartialPump_Simple</code>.</p>
</html>"));
end TurboPump;
