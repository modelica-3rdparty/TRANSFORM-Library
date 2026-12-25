within TRANSFORM.Fluid.Machines;
model Turbine_SinglePhase_Stodola "Single-phase turbine model with Stodola's law"
  extends BaseClasses.PartialTurbine(eta_is=1.0,eta_mech=1.0);

  parameter Real partialArc_nominal=1 "Nominal partial arc admission fraction";
  parameter SI.MassFlowRate m_flow_nominal=m_flow_start "Nominal mass flow rate";
  // Nominal Inlet Parameters for Kt
  parameter Boolean use_Stodola=true
    "= true to use Stodola's law, false for flow ~ inlet pressure"
    annotation (Dialog(group="Stodola's Law Coefficient"));
  parameter SI.Area Kt_constant=0.01 "User specified flow area coefficient"
    annotation (Dialog(group="Stodola's Law Coefficient", enable=if not
          use_NominalInlet and use_Stodola then true else false));
  parameter Boolean use_NominalInlet=true
    "= true to size Kt at the nominal point, false to use Kt_constant"
    annotation (Dialog(group="Stodola's Law Coefficient", enable=use_Stodola));
  parameter SI.Pressure p_inlet_nominal=p_a_start "Nominal inlet pressure";
  parameter SI.Pressure p_outlet_nominal=p_b_start "Nominal outlet pressure"
    annotation (Dialog(group="Stodola's Law Coefficient", enable=if
          use_NominalInlet and use_Stodola then true else false));
  parameter Boolean use_T_nominal=true
    "= true to size Kt from T_nominal, false from d_nominal" annotation (Dialog(group="Stodola's Law Coefficient",
        enable=if use_NominalInlet and use_Stodola then true else false));
  parameter SI.Temperature T_nominal=if use_T_start then T_a_start else
      Medium.temperature_phX(p_inlet_nominal, h_a_start, X_start) "Nominal inlet temperature"
    annotation (Dialog(group="Stodola's Law Coefficient", enable=if
          use_NominalInlet and use_T_nominal and use_Stodola then true else false));
  parameter SI.Density d_nominal=d_inlet_T_nominal "Nominal inlet density" annotation (Dialog(group="Stodola's Law Coefficient",
        enable=if use_NominalInlet and not use_T_nominal and use_Stodola then true
           else false));
  final parameter SI.Area Kt(fixed=false) "Flow area coefficient";

  Modelica.Blocks.Interfaces.RealInput partialArc "Partial arc admission fraction, 1 if not connected" annotation (Placement(
        transformation(extent={{-60,-50},{-40,-30}}, rotation=0),
        iconTransformation(extent={{-60,-50},{-40,-30}})));

Real p_ratio "Outlet to inlet pressure ratio";

protected
  // An enthalpy also fixes the density of wet steam, a temperature does not. So h_a_start sets the
  // density, unless the user gives a T_nominal that is not the temperature at h_a_start.
  final parameter SI.Density d_inlet_T_nominal=if use_T_start or abs(T_nominal -
      Medium.temperature_phX(p_inlet_nominal, h_a_start, X_start)) > 0.05 then
      Medium.density(Medium.setState_phX(p_inlet_nominal, Medium.specificEnthalpy_pTX(p_inlet_nominal,
      T_nominal, X_start), X_start)) else Medium.density_phX(
      p_inlet_nominal, h_a_start, X_start) "Inlet density at T_nominal, or at h_a_start";
initial equation
  if use_NominalInlet then
    if use_T_nominal then
      Kt = m_flow_nominal/(partialArc_nominal*sqrt(p_inlet_nominal*d_inlet_T_nominal)*
        Modelica.Fluid.Utilities.regRoot(1 - (p_outlet_nominal/p_inlet_nominal)
        ^2));
    else
      Kt = m_flow_nominal/(partialArc_nominal*sqrt(p_inlet_nominal*d_nominal)*
        Modelica.Fluid.Utilities.regRoot(1 - (p_outlet_nominal/p_inlet_nominal)
        ^2));
    end if;
  else
    Kt = Kt_constant;
  end if;

equation
  p_ratio = port_b.p/port_a.p;
  if cardinality(partialArc) == 0 then
    partialArc = 1.0 "Default value if not connected";
  end if;

  if use_Stodola then
    m_flow = homotopy(Kt*partialArc*sqrt(port_a.p*max(Medium.density(state_a), 0.01))
      *Modelica.Fluid.Utilities.regRoot(1 - p_ratio^2), partialArc/
      partialArc_nominal*m_flow_nominal/p_inlet_nominal*port_a.p);
  else
    m_flow = homotopy(port_a.p*partialArc/partialArc_nominal*m_flow_nominal/p_inlet_nominal,
      partialArc/partialArc_nominal*m_flow_nominal/p_inlet_nominal*port_a.p);
  end if;

  annotation (
    defaultComponentName="turbine",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>A turbine for a single-phase medium whose flow follows Stodola's law, the ellipse relation between flow and pressures of a turbine with many stages. <code>SteamTurbine</code> is its counterpart for steam.</p>
<h4>Equations</h4>
<pre>m_flow = Kt*partialArc*sqrt(p_in*d_in)*sqrt(1 - (p_out/p_in)^2)</pre>
<p>For an ideal gas this is <code>m_flow*sqrt(T_in)/p_in = k*sqrt(1 - (p_out/p_in)^2)</code> [Dixon1998, Eq. 4.32] with <code>k = Kt*partialArc/sqrt(R)</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>partialArc</code> reduces the flow without a loss of efficiency. For throttling, put a valve before the turbine.</li>
</ul>
<h4>Use</h4>
<ul>
<li><code>Kt</code> is sized with the inlet density at <code>T_a_start</code>, or with <code>use_T_start = false</code> at <code>h_a_start</code>. For another nominal point set <code>T_nominal</code>, or <code>d_nominal</code> with <code>use_T_nominal = false</code>. With <code>use_T_start = false</code>, a <code>T_nominal</code> within 0.05 K of the temperature at <code>h_a_start</code> counts as that point, and <code>h_a_start</code> sets the density.</li>
<li><code>m_flow_nominal</code> is the flow at the nominal pressures and the admission <code>partialArc_nominal</code>.</li>
</ul>
<h4>References</h4>
<p>[Dixon1998] Dixon, S. L. <i>Fluid Mechanics and Thermodynamics of Turbomachinery</i>. 4th ed., Butterworth-Heinemann, 1998.</p>
</html>"));
end Turbine_SinglePhase_Stodola;
