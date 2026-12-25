within TRANSFORM.Fluid.Machines;
model SteamTurbine
  "Steam turbine model with Stodola's law"
  extends TRANSFORM.Fluid.Machines.BaseClasses.SteamTurbineBase;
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
      Kt = m_flow_nominal/(partialArc_nominal*sqrt(p_inlet_nominal*d_inlet_T_nominal)*Modelica.Fluid.Utilities.regRoot(1 - (
        p_outlet_nominal/p_inlet_nominal)^2));
    else
      Kt = m_flow_nominal/(partialArc_nominal*sqrt(p_inlet_nominal*d_nominal)*
        Modelica.Fluid.Utilities.regRoot(1 - (p_outlet_nominal/p_inlet_nominal)
        ^2));
    end if;
  else
    Kt = Kt_constant;
  end if;
equation
  if use_Stodola then
    m_flow = homotopy(Kt*partialArc*sqrt(p_in*Medium.density(state_a))*
      Modelica.Fluid.Utilities.regRoot(1 - p_ratio^2), partialArc/
      partialArc_nominal*m_flow_nominal/p_inlet_nominal*p_in) "Stodola's law";
  else
    m_flow = homotopy(portHP.p*partialArc/partialArc_nominal*m_flow_nominal/p_inlet_nominal,
      partialArc/partialArc_nominal*m_flow_nominal/p_inlet_nominal*p_in);
  end if;
  annotation (defaultComponentName="steamTurbine", Documentation(info="<html>
<p>A steam turbine whose flow follows Stodola's law, the ellipse relation between flow and pressures of a turbine with many stages [Cooke1985]. Its outlet enthalpy follows from the isentropic efficiency <code>Eta_wetSteam</code>, which can fall with moisture. <code>MultiStageTurbine</code> joins several of these with extraction taps between them.</p>
<h4>Equations</h4>
<pre>m_flow = Kt*partialArc*sqrt(p_in*d_in)*sqrt(1 - (p_out/p_in)^2)</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>partialArc</code> is admission over part of the arc: it reduces the flow without a loss of efficiency. For throttling, put a valve before the turbine.</li>
<li>The turbine has no shaft inertia; if needed, connect a <code>Modelica.Mechanics.Rotational.Components.Inertia</code> to the shaft.</li>
</ul>
<h4>Use</h4>
<ul>
<li><code>Kt</code> is sized with the inlet density at <code>T_a_start</code>, or with <code>use_T_start = false</code> at <code>h_a_start</code>. For another nominal point set <code>T_nominal</code>, or <code>d_nominal</code> with <code>use_T_nominal = false</code>. A <code>T_nominal</code> on the liquid side makes <code>Kt</code>, and so the flow, far too small. With <code>use_T_start = false</code>, a <code>T_nominal</code> within 0.05 K of the temperature at <code>h_a_start</code> counts as that point, and <code>h_a_start</code> sets the density.</li>
<li><code>m_flow_nominal</code> is the flow at the nominal pressures and the admission <code>partialArc_nominal</code>.</li>
</ul>
<h4>References</h4>
<p>[Cooke1985] Cooke, D. H. <i>On Prediction of Off-Design Multistage Turbine Pressures by Stodola's Ellipse</i>. Journal of Engineering for Gas Turbines and Power, 107(3), 596-606, 1985. doi:10.1115/1.3239778</p>
</html>", revisions="<html>
</html>"));
end SteamTurbine;
