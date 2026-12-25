within TRANSFORM.Fluid.Machines.BaseClasses;
partial model PartialTurboPump "Base model for shaft-driven four-quadrant pumps"
  extends PartialPump_Simple(final m_flow_band=m_flow_small);

  Modelica.Mechanics.Rotational.Interfaces.Flange_a shaft "Shaft driving one pump" annotation (Placement(
        transformation(extent={{-10,50},{10,70}}, rotation=0),
        iconTransformation(extent={{-10,50},{10,70}})));

  parameter SI.AngularVelocity omega_nominal=Modelica.Units.Conversions.from_rpm(1500)
    "Pump speed"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));
  parameter SI.Length diameter_nominal=0.1524 "Impeller diameter"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));
  parameter SI.PressureDifference dp_nominal=p_b_start - p_a_start
    "Pressure increase"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));
  parameter SI.MassFlowRate m_flow_nominal=m_flow_start/nParallel "Mass flow rate"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));
  parameter SI.Density d_nominal=d_start "Density at the nominal point; by default that of the start values, so set it"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));

  final parameter SI.VolumeFlowRate V_flow_nominal=m_flow_nominal/d_nominal "Nominal volume flow rate";
  final parameter SI.Height head_nominal=dp_nominal/(d_nominal*Modelica.Constants.g_n) "Nominal head";

  final parameter SI.Density d_start=Medium.density_phX(
      p_a_start,
      h_a_start,
      X_start) "Start density";
  final parameter SI.Power W_nominal = V_flow_nominal*dp_nominal "Nominal hydraulic power";

  final parameter SI.VolumeFlowRate V_flow_start=m_flow_start/nParallel/d_start "Start volume flow rate of one pump";
  final parameter SI.Length head_start=(p_b_start - p_a_start)/Modelica.Constants.g_n
      /d_start "Start head";

  SI.AngularVelocity omega(start=omega_nominal) "Shaft rotational speed";

  SI.Temperature T_a = Medium.temperature(state_a) "Temperature of the fluid arriving at port_a";
  SI.Pressure p_a = port_a.p "Pressure at port_a";
  SI.Density d_a = Medium.density(state_a) "Density of the fluid arriving at port_a";
  //SI.Temperature T_b = Medium.temperature(state_b);
  SI.Pressure p_b = port_b.p "Pressure at port_b";
  //SI.Density d_b = Medium.density(state_b);

  SI.VolumeFlowRate V_flow_a "Volume flow rate of one pump at d_a";
  //SI.VolumeFlowRate V_flow_b;
  SI.Length head
    "Pump head (SI.Length, not SI.Height: Height has min = 0 and the head is negative with flow forward through a slow or stopped pump)";

  SI.Power Q_mech "Shaft power of one pump";
  SI.Angle phi(start=0) "Shaft rotation angle";
  SI.Torque tau "Shaft torque of one pump";

  SI.Acceleration g_n = Modelica.Constants.g_n "Gravitational acceleration";

  parameter SI.MassFlowRate m_flow_small(min=0)=0.01*m_flow_nominal
    "Without storage (V = 0) the enthalpy rise and the heat and trace substances of the optional ports are regularized where |m_flow| is below this value; 0 for none (dh is then singular at zero flow)"
    annotation (Dialog(tab="Advanced"));

equation


  m_flow = d_a*V_flow_a;
  //m_flow = d_b*V_flow_b;

  // Mechanical shaft power
  W = Q_mech;
  Q_mech = omega*tau;

  // Mechanical boundary conditions
  tau = shaft.tau;
  phi = shaft.phi;
  der(phi) = omega;

  dp = d_a*g_n*head;

  if not V > 0 then
    // Without storage: enthalpy rise W/|m_flow| for |m_flow| >= m_flow_small; below it |m_flow|
    // is replaced by the C1 quadratic (m_flow^2/m_flow_small + m_flow_small)/2 >= m_flow_small/2,
    // so dh stays finite at zero flow. With m_flow_small = 0 the divisor is |m_flow|.
    dh = W/noEvent(if abs(m_flow) >= m_flow_small then abs(m_flow) else (m_flow^2/
      m_flow_small + m_flow_small)/2);
  end if;
  // Efficiency, an output only
  eta_is = noEvent(if abs(dh) > dh_small then dh_ideal/dh else 0);

  annotation (Documentation(info="<html>
<p>Base of <code>TurboPump</code> and <code>TurboPump_homologouscurves</code>: a pump driven through a shaft, whose head and torque come from the extending model. The ports, the volume and the behavior at zero flow are described in <code>PartialPump_Simple</code>.</p>
<h4>Equations</h4>
<pre>m_flow = d_a*V_flow_a
dp = d_a*g_n*head
W = omega*tau</pre>
<p><code>d_a</code> is the density of the fluid arriving at <code>port_a</code>. Flow, head, power and torque are those of one pump.</p>
<h4>Use</h4>
<ul>
<li>An extending model adds two equations, one for <code>head</code> and one for <code>tau</code>, that hold for either sign of the flow and the speed.</li>
<li>Set <code>omega_nominal</code>. It is in rad/s; the default is 1500 rpm, 157.08 rad/s.</li>
<li>Set <code>dp_nominal</code>, <code>m_flow_nominal</code> and <code>d_nominal</code>: by default they follow the start values, so a new start value would change the pump.</li>
<li>The model has no inertia: connect one to <code>shaft</code>. The shaft carries the torque of one pump, not of all <code>nParallel</code>.</li>
</ul>
</html>"));
end PartialTurboPump;
