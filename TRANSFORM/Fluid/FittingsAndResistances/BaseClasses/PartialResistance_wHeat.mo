within TRANSFORM.Fluid.FittingsAndResistances.BaseClasses;
partial model PartialResistance_wHeat "Base class for flow resistances with heat input"
  extends PartialResistanceInterface;

  Medium.ThermodynamicState state "State of the arriving fluid, used for the properties";
  SI.PressureDifference dp "Pressure drop, port_a.p - port_b.p";
  SI.MassFlowRate m_flow "Mass flow rate from port_a to port_b";
  SI.SpecificEnthalpy dh "Enthalpy rise of the fluid by the heat input, in the direction of the flow";
  parameter Boolean showName=true "= true to show the component name on the icon" annotation (Dialog(tab="Visualization"));

  parameter Boolean use_HeatPort=false "= true to add a heat port"
    annotation (Dialog(tab="Advanced", group="Heat Transfer"), Evaluate=true);
  input SI.HeatFlowRate Q_gen=0 "Internal heat generation"
    annotation (Dialog(tab="Advanced", group="Heat Transfer"));
  parameter SI.MassFlowRate m_flow_small=1e-6 "Below this flow the fluid takes up only a part of the heat; keep it well below the working flow"
    annotation (Dialog(tab="Advanced", group="Heat Transfer"));

  HeatAndMassTransfer.Interfaces.HeatPort_State heatPort(T=Medium.temperature(
        if m_flow >= 0 then Medium.setState_phX(port_b.p, port_b.h_outflow, port_b.Xi_outflow)
        else Medium.setState_phX(port_a.p, port_a.h_outflow, port_a.Xi_outflow)),
        Q_flow=Q_flow_internal) if use_HeatPort "Heat into the fluid, at the temperature of the leaving fluid" annotation (Placement(
        transformation(extent={{-10,50},{10,70}}), iconTransformation(extent={{-10,
            50},{10,70}})));
protected
  SI.HeatFlowRate Q_flow_internal;

equation
  if not use_HeatPort then
    Q_flow_internal = 0;
  end if;

  // Both signs of the flow: heat into the fluid raises the enthalpy at the outlet, whichever port that is.
  dh = (Q_flow_internal + Q_gen)/noEvent(max(abs(m_flow), m_flow_small));

  port_a.m_flow + port_b.m_flow = 0;
  dp = port_a.p - port_b.p;

  m_flow = port_a.m_flow;

  state = Medium.setState_phX(
    if m_flow >= 0 then port_a.p else port_b.p,
    if m_flow >= 0 then inStream(port_a.h_outflow) else inStream(port_b.h_outflow),
    if m_flow >= 0 then inStream(port_a.Xi_outflow) else inStream(port_b.Xi_outflow));

  // Stream variables balance
  port_a.h_outflow = inStream(port_b.h_outflow) + dh;
  port_b.h_outflow = inStream(port_a.h_outflow) + dh;
  port_a.Xi_outflow = inStream(port_b.Xi_outflow);
  port_b.Xi_outflow = inStream(port_a.Xi_outflow);
  port_a.C_outflow = inStream(port_b.C_outflow);
  port_b.C_outflow = inStream(port_a.C_outflow);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-60,-60},{60,60}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/Resistance_Fluid.jpg"),
          Text(
          extent={{-149,-68},{151,-108}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName))}), Diagram(coordinateSystem(
          preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the resistances that heat or cool the fluid that passes. The flow at the two ports is equal and nothing is stored, so all heat goes into the passing fluid.</p>
<h4>Equations</h4>
<pre>dh = (heatPort.Q_flow + Q_gen)/abs(m_flow)
outlet enthalpy = inlet enthalpy + dh        in both flow directions</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>Fluid at rest can not take up heat here. Below <code>m_flow_small</code>, <code>dh</code> stays at its value for <code>m_flow_small</code>: the fluid takes up the fraction <code>abs(m_flow)/m_flow_small</code> of the heat, and none at rest. The rest of the heat is lost from the balance. If the flow stops while heat is supplied, use a volume, which stores it. <code>m_flow_small</code> should lie well below the working flow. With much heat the enthalpy at a small flow can leave the range of the medium, and with <code>use_HeatPort</code> the run then stops, because the temperature of <code>heatPort</code> is calculated from it. A wall behind a resistance does not lead there, a given heat flow does: raise <code>m_flow_small</code> then, or give the heat as <code>Q_gen</code> without the heat port.</li>
<li>A given heat can stall the simulation when the flow between two volumes dies out: the heat goes into the volume downstream, which expands and turns the flow back, again and again. For water, set <code>m_flow_small</code> to at least the heat divided by 1e6 J/kg, for example 1e-4 kg/s for 100 W. If that is not well below the working flow, use a volume instead. With a wall at <code>heatPort</code> OpenModelica can stall there too; a tolerance of 1e-7 can help.</li>
<li>The temperature of <code>heatPort</code> is that of the leaving fluid, as in a mixed volume: a wall can not heat the fluid beyond its own temperature, nor cool it below. It jumps where the flow reverses between fluids of different temperature. <code>state</code>, for the properties in the pressure loss relation, is that of the arriving fluid.</li>
<li>Along a real wall the temperature difference falls from the inlet to the outlet, so more heat passes than with the leaving temperature. For a wall that comes close to that limit use a pipe with several volumes.</li>
</ul>
<h4>Use</h4>
<ul>
<li>A class that extends this one gives the relation between <code>dp</code> and <code>m_flow</code>.</li>
</ul>
</html>"));
end PartialResistance_wHeat;
