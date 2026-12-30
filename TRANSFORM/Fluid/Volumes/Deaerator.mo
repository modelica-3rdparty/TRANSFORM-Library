within TRANSFORM.Fluid.Volumes;
model Deaerator "Deaerator vessel model with a liquid level"
  import TRANSFORM.Types.Dynamics;
  import Modelica.Constants.pi;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  extends BaseClasses.Icon_TwoVolume;
  // Geometry Model
  replaceable model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder
    constrainedby TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.GenericVolume
    "Shape and dimensions" annotation (Dialog(group="Geometry"), choicesAllMatching=true);
  Geometry geometry(V_liquid=V, level_start=level_start) "Shape and dimensions"
    annotation (Placement(transformation(extent={{-78,82},{-62,98}})));
  extends TRANSFORM.Fluid.Volumes.BaseClasses.PartialVolume_wlevel(
  redeclare replaceable package Medium =
        Modelica.Media.Water.StandardWater
    constrainedby Modelica.Media.Interfaces.PartialTwoPhaseMedium,
    final level=geometry.level,
    final saturatedLiquid=not use_VaporMass,
    V_total=geometry.V - geometry.V_displaced,
    m(start=geometry.V_liquid_start*Medium.bubbleDensity(Medium.setSat_p(p_start)) + (if use_VaporMass then geometry.V_vapor_start*
          Medium.dewDensity(Medium.setSat_p(p_start)) else 0)),
    U(start=geometry.V_liquid_start*(Medium.bubbleDensity(Medium.setSat_p(p_start))*Medium.bubbleEnthalpy(Medium.setSat_p(p_start)) - p_start)
           + (if use_VaporMass then geometry.V_vapor_start*(Medium.dewDensity(Medium.setSat_p(p_start))*Medium.dewEnthalpy(
          Medium.setSat_p(p_start)) - p_start) else 0)),
    level_start=geometry.level_0,
    T_start=Medium.saturationTemperature(p_start),
    h_start=if use_VaporMass then (geometry.V_liquid_start*Medium.bubbleDensity(Medium.setSat_p(p_start))*Medium.bubbleEnthalpy(
        Medium.setSat_p(p_start)) + geometry.V_vapor_start*Medium.dewDensity(Medium.setSat_p(p_start))*Medium.dewEnthalpy(
        Medium.setSat_p(p_start)))/(geometry.V_liquid_start*Medium.bubbleDensity(Medium.setSat_p(p_start)) + geometry.V_vapor_start*
        Medium.dewDensity(Medium.setSat_p(p_start))) else Medium.bubbleEnthalpy(Medium.setSat_p(p_start)),
    medium(phase(start = if (h_start < Medium.bubbleEnthalpy(Medium.setSat_p(p_start)) or h_start > Medium.dewEnthalpy(Medium.setSat_p(p_start)) or p_start >
             Medium.fluidConstants[1].criticalPressure) then 1 else 2)));
  input SI.Density d_wall=0 "Density of wall" annotation (Dialog(group="Inputs"));
  input SI.SpecificHeatCapacity cp_wall= 0 "Wall specific heat capacity" annotation (Dialog(group="Inputs"));
  input SI.Temperature T_external=293.15 "External atmospheric temperature" annotation (Dialog(group="Inputs Heat Transfer"));
  input SI.CoefficientOfHeatTransfer alpha_external=0
    "Heat transfer coefficient between wall and external environment (T_external)"
    annotation (Dialog(group="Inputs Heat Transfer"));
  input SI.CoefficientOfHeatTransfer alpha_internal=200
    "Heat transfer coefficient between wall and internal state" annotation (
     Dialog(group="Inputs Heat Transfer"));
  parameter SI.Temperature Twall_start=293.15 "Initial wall temperature"
    annotation (Dialog(tab="Initialization"));
  // A model that sets only g_n_start keeps that gravity during the run; otherwise this is systemTF.g_n.
  input SI.Acceleration g_n=if abs(g_n_start - systemTF.g_n_start) > Modelica.Constants.eps then g_n_start else systemTF.g_n
    "Gravitational acceleration" annotation (Dialog(tab="Advanced"));
  parameter SI.Acceleration g_n_start=systemTF.g_n_start
    "Initial gravitational acceleration" annotation (Dialog(tab="Advanced"));
  SI.HeatFlowRate Q_flow_WInt "Heat flow from the wall to the internal state";
  SI.HeatFlowRate Q_flow_WExt "Heat flow from the wall to the atmosphere";
  SI.Temperature Twall(start=Twall_start) "Wall temperature";
  SI.HeatCapacity Cwall = d_wall*cp_wall*geometry.V_wall "Wall heat capacitance";
  Interfaces.FluidPort_State feed(redeclare package Medium = Medium) "Feed port at the vessel pressure"
    annotation (Placement(transformation(extent={{-80,60},{-60,80}}),
        iconTransformation(extent={{-80,60},{-60,80}})));
  Interfaces.FluidPort_State steam(redeclare package Medium = Medium) "Steam port at the vessel pressure"
    annotation (Placement(transformation(extent={{60,60},{80,80}}),
        iconTransformation(extent={{60,60},{80,80}})));
  Interfaces.FluidPort_State drain(redeclare package Medium = Medium) "Liquid drain port at the vessel bottom"
    annotation (Placement(transformation(extent={{-10,-90},{10,-70}}),
        iconTransformation(extent={{-10,-90},{10,-70}})));
  BaseClasses.Summary_Deaerator summary(
    p=medium.p,
    h_in=noEvent(actualStream(feed.h_outflow)),
    h_out_steam=noEvent(actualStream(steam.h_outflow)),
    h_out_condensate=noEvent(actualStream(drain.h_outflow)),
    m_flow_in=feed.m_flow,
    m_flow_out_steam=-steam.m_flow,
    m_flow_out_condensate=-drain.m_flow,
    level=geometry.level_meas,
    level_max=geometry.level_meas_max,
    level_min=geometry.level_meas_min,
    x=mediaProps.x_abs,
    T_gas=medium.T,
    T_liquid=medium.T,
    T_wall=Twall,
    Q_loss=Q_flow_WExt,
    m=m) "Convenience quantities for analysis and visualization" annotation (Placement(transformation(extent={{80,-100},{100,-80}})));
  Media.BaseProperties2Phase mediaProps(redeclare package Medium = Medium,
      state=medium.state) "Two-phase properties of the fluid"
    annotation (Placement(transformation(extent={{-100,-100},{-80,-80}})));
  // Visualization
  parameter Boolean showName=true "= true to show the component name on the icon" annotation (Dialog(tab="Visualization"));
initial equation
  if energyDynamics == Dynamics.FixedInitial then
      Twall = Twall_start;
  elseif energyDynamics == Dynamics.SteadyStateInitial then
      der(Twall) = 0;
  end if;
equation
  assert(not use_VaporMass or geometry.V_vapor > -1e-6*geometry.V or geometry.V <= geometry.V_displaced, "No space is left for the vapor: the liquid and the parts inside, such as tubes, together fill the vessel.");
  //Wall energy balance
  assert(energyDynamics <> Dynamics.FixedInitial or Cwall > 0 or alpha_internal + alpha_external <= 0, "The wall has no heat capacity: give its density d_wall, its specific heat capacity cp_wall and the wall thickness of the geometry (th_wall).");
  if energyDynamics == Dynamics.SteadyState then
    0 = -Q_flow_WInt - Q_flow_WExt;
  else
    Cwall*der(Twall) = -Q_flow_WInt - Q_flow_WExt;
  end if;
  mb = feed.m_flow + steam.m_flow + drain.m_flow;
  Ub = feed.m_flow*actualStream(feed.h_outflow) + steam.m_flow*actualStream(
    steam.h_outflow) + drain.m_flow*actualStream(drain.h_outflow) + Q_flow_WInt;
  for i in 1:Medium.nXi loop
    mXib[i] = feed.m_flow*actualStream(feed.Xi_outflow[i]) + drain.m_flow*
      actualStream(drain.Xi_outflow[i]) + steam.m_flow*actualStream(steam.Xi_outflow[
      i]);
  end for;
  for i in 1:Medium.nC loop
    mCb[i] = feed.m_flow*actualStream(feed.C_outflow[i]) + drain.m_flow*
      actualStream(drain.C_outflow[i]) + steam.m_flow*actualStream(steam.C_outflow[
      i]);
  end for;
  if use_VaporMass then
    V = (1 - mediaProps.x_abs)*m/mediaProps.rho_lsat;
  else
    // The same as the equation above: with m = V*medium.d the amount cancels out of it.
    // Written this way, a tool that is given the pressure does not look for m in it.
    medium.d = mediaProps.rho_lsat;
  end if;
  Q_flow_WExt = alpha_external*geometry.surfaceArea_outer*(Twall - T_external);
  Q_flow_WInt = alpha_internal*geometry.surfaceArea*(Twall - medium.T);
  // Boundary conditions
  feed.p = medium.p;
  feed.h_outflow =mediaProps.h_lsat;
  feed.Xi_outflow = medium.Xi;
  feed.C_outflow = C;
  drain.p =medium.p + mediaProps.rho_lsat*g_n*level;
  drain.h_outflow =mediaProps.h_lsat;
  drain.Xi_outflow = medium.Xi;
  drain.C_outflow = C;
  steam.p = medium.p;
  steam.h_outflow =mediaProps.h_vsat;
  steam.Xi_outflow = medium.Xi;
  steam.C_outflow = C;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Ellipse(extent={{56,44},{48,36}}, lineColor={28,108,200}),
        Ellipse(extent={{76,52},{68,44}}, lineColor={28,108,200}),
        Ellipse(extent={{70,36},{62,28}}, lineColor={28,108,200}),
        Ellipse(extent={{78,20},{70,12}}, lineColor={28,108,200}),
        Ellipse(extent={{54,20},{46,12}}, lineColor={28,108,200}),
        Line(points={{-70,54},{-70,28}}, color={28,108,200}),
        Line(points={{-66,54},{-62,40}}, color={28,108,200}),
        Line(points={{-74,54},{-78,42}}, color={28,108,200}),
        Ellipse(extent={{-50,56},{-58,48}}, lineColor={28,108,200}),
        Ellipse(extent={{-78,34},{-86,26}}, lineColor={28,108,200})}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Deaerator vessel with a liquid level and one fluid temperature. The feed streams mix in it, saturated liquid leaves at <code>drain</code> and saturated vapor at <code>steam</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The vapor above the liquid holds no mass or energy unless <code>use_VaporMass=true</code>. Without it, steady states are right, but with little liquid the pressure changes too fast.</li>
<li>The wall has one temperature. It exchanges heat with the fluid through its inner area and with the outside through its outer area.</li>
<li>Dissolved gases are not stripped: a trace substance has the same concentration at <code>drain</code> and at <code>steam</code>.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Give the wall a heat capacity with <code>d_wall</code>, <code>cp_wall</code> and the wall thickness of the geometry. The defaults give none. The run then stops at the start with <code>energyDynamics=FixedInitial</code>; with a free start the wall has the temperature at which its heat flows balance, which not every tool can start.</li>
<li>A wall with mass (<code>d_wall</code>, <code>cp_wall</code>) starts at <code>Twall_start</code>, 293.15 K unless given, with <code>energyDynamics = FixedInitial</code>, and then takes heat from a hotter fluid until it is warm.</li>
<li><code>BaseClasses.PartialVolume_wlevel</code> says what the start options fix.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Volumes/Deaerator.html\">Deaerator</a> (web page).</p>
</html>"));
end Deaerator;
