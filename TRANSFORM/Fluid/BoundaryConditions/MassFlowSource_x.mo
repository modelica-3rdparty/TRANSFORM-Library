within TRANSFORM.Fluid.BoundaryConditions;
model MassFlowSource_x
  "Mass flow source model with prescribed vapor quality"
  extends BaseClasses.PartialFlowSource(redeclare replaceable package Medium =
        Modelica.Media.Water.StandardWater constrainedby
      Modelica.Media.Interfaces.PartialTwoPhaseMedium);
  parameter Boolean use_m_flow_in = false
    "= true to take the mass flow rate from m_flow_in, false from m_flow"
    annotation(Evaluate=true, HideResult=true, choices(checkBox=true));
  parameter Boolean use_x_in = false
    "= true to take the vapor quality from x_in, false from x"
    annotation(Evaluate=true, HideResult=true, choices(checkBox=true));
  parameter Boolean use_C_in = false
    "= true to take the trace substances from C_in, false from C"
    annotation(Evaluate=true, HideResult=true, choices(checkBox=true));
  parameter Medium.MassFlowRate m_flow = 0
    "Fixed mass flow rate going out of the fluid port"
    annotation (Dialog(enable = not use_m_flow_in));
  parameter SItf.NonDim x = 1
    "Fixed value of vapor quality: 0 saturated liquid, 1 saturated vapor"
    annotation (Dialog(enable = not use_x_in));
  parameter Medium.ExtraProperty C[Medium.nC](
       quantity=Medium.extraPropertiesNames)=fill(0, Medium.nC)
    "Fixed values of trace substances"
    annotation (Dialog(enable = (not use_C_in) and Medium.nC > 0));
  Modelica.Blocks.Interfaces.RealInput m_flow_in(unit="kg/s") if use_m_flow_in
    "Prescribed mass flow rate going out of the fluid port"
    annotation (Placement(transformation(extent={{-120,60},{-80,100}})));
  Modelica.Blocks.Interfaces.RealInput x_in(unit="1") if use_x_in
    "Prescribed fluid vapor quality"
    annotation (Placement(transformation(extent={{-140,20},{-100,60}}), iconTransformation(extent={{-140,20},{-100,60}})));
  Modelica.Blocks.Interfaces.RealInput C_in[Medium.nC]
                                                     if use_C_in
    "Prescribed boundary trace substances"
    annotation (Placement(transformation(extent={{-120,-100},{-80,-60}}), iconTransformation(extent={{-120,-100},{-80,-60}})));
protected
  Modelica.Blocks.Interfaces.RealInput m_flow_in_internal(unit="kg/s")
    "Needed to connect to conditional connector";
  Modelica.Blocks.Interfaces.RealInput x_in_internal(unit="1")
    "Needed to connect to conditional connector";
  Modelica.Blocks.Interfaces.RealInput C_in_internal[Medium.nC]
    "Needed to connect to conditional connector";
equation
  connect(m_flow_in, m_flow_in_internal);
  connect(x_in, x_in_internal);
  connect(C_in, C_in_internal);
  if not use_m_flow_in then
    m_flow_in_internal = m_flow;
  end if;
  if not use_x_in then
    x_in_internal = x;
  end if;
  if not use_C_in then
    C_in_internal = C;
  end if;
  assert(medium.p > Medium.fluidConstants[1].triplePointPressure and medium.p < Medium.fluidConstants[1].criticalPressure,
    "A vapor quality needs a pressure between the triple point and the critical point of the medium");
  // Without a variable for the saturation record, so that tools can differentiate h beside a volume.
  medium.h = (1 - x_in_internal)*Medium.bubbleEnthalpy(Medium.setSat_p(medium.p)) + x_in_internal*Medium.dewEnthalpy(Medium.setSat_p(medium.p));
  sum(ports.m_flow) = -m_flow_in_internal;
  ports.C_outflow = fill(C_in_internal, nPorts);
  annotation (defaultComponentName="boundary",
    Icon(coordinateSystem(
        preserveAspectRatio=false,
        extent={{-100,-100},{100,100}}), graphics={
        Rectangle(
          extent={{36,45},{100,-45}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={0,127,255}),
        Ellipse(
          extent={{-100,80},{60,-80}},
          lineColor={0,0,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-60,70},{60,0},{-60,-68},{-60,70}},
          lineColor={0,0,255},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-54,32},{16,-30}},
          textColor={255,0,0},
          textString="ṁ"),
        Text(
          visible=use_m_flow_in,
          extent={{-185,132},{-45,100}},
          textColor={0,0,0},
          textString="m_flow"),
        Text(
          visible=use_x_in,
          extent={{-113,72},{-73,38}},
          textColor={0,0,0},
          textString="x"),
        Text(
          visible=use_C_in,
          extent={{-155,-98},{-35,-126}},
          textColor={0,0,0},
          textString="C")}),
    Documentation(info="<html>
<p>Supplies a set mass flow with a set vapor quality at the pressure of the port, for a medium with a liquid and a vapor phase. When the state and the trace substances have an effect, and what to connect, is on the page of <a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions\">BoundaryConditions</a>.</p>
<h4>Use</h4>
<ul>
<li>Choose <code>Medium</code>: the default is water, whatever is connected.</li>
<li><code>x = 0</code> is saturated liquid and <code>x = 1</code> saturated vapor. Values outside this range are allowed and mean subcooled liquid and superheated vapor: the enthalpy <code>h = h_bubble + x*(h_dew - h_bubble)</code> goes on along the same line.</li>
<li>The enthalpy follows the pressure of the connected component.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/BoundaryConditions/MassFlowSource_x.html\">Mass flow source</a> (web page).</p>
</html>"));
end MassFlowSource_x;
