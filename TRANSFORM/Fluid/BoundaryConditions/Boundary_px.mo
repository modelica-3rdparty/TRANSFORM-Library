within TRANSFORM.Fluid.BoundaryConditions;
model Boundary_px
  "Fluid boundary model with prescribed pressure and vapor quality"
  extends BaseClasses.PartialSource(redeclare replaceable package Medium =
        Modelica.Media.Water.StandardWater constrainedby
      Modelica.Media.Interfaces.PartialTwoPhaseMedium);
  parameter Boolean use_p_in = false
    "= true to take the pressure from p_in, false from p"
    annotation(Evaluate=true, HideResult=true, choices(checkBox=true));
  parameter Boolean use_x_in = false
    "= true to take the vapor quality from x_in, false from x"
    annotation(Evaluate=true, HideResult=true, choices(checkBox=true));
  parameter Boolean use_C_in = false
    "= true to take the trace substances from C_in, false from C"
    annotation(Evaluate=true, HideResult=true, choices(checkBox=true));
  parameter Medium.AbsolutePressure p = Medium.p_default
    "Fixed value of pressure"
    annotation (Dialog(enable = not use_p_in));
  parameter SItf.NonDim x = 1
    "Fixed value of vapor quality: 0 saturated liquid, 1 saturated vapor"
    annotation (Dialog(enable = not use_x_in));
  parameter Medium.ExtraProperty C[Medium.nC](
       quantity=Medium.extraPropertiesNames)=fill(0, Medium.nC)
    "Fixed values of trace substances"
    annotation (Dialog(enable = (not use_C_in) and Medium.nC > 0));
  Modelica.Blocks.Interfaces.RealInput p_in(unit="Pa") if use_p_in
    "Prescribed boundary pressure"
    annotation (Placement(transformation(extent={{-140,60},{-100,100}})));
  Modelica.Blocks.Interfaces.RealInput x_in(unit="1") if use_x_in
    "Prescribed boundary vapor quality"
    annotation (Placement(transformation(extent={{-140,20},{-100,60}})));
  Modelica.Blocks.Interfaces.RealInput C_in[Medium.nC] if use_C_in
    "Prescribed boundary trace substances"
    annotation (Placement(transformation(extent={{-140,-100},{-100,-60}})));
protected
  Modelica.Blocks.Interfaces.RealInput p_in_internal(unit="Pa")
    "Needed to connect to conditional connector";
  Modelica.Blocks.Interfaces.RealInput x_in_internal(unit="1")
    "Needed to connect to conditional connector";
  Modelica.Blocks.Interfaces.RealInput C_in_internal[Medium.nC]
    "Needed to connect to conditional connector";
equation
  connect(p_in, p_in_internal);
  connect(x_in, x_in_internal);
  connect(C_in, C_in_internal);
  if not use_p_in then
    p_in_internal = p;
  end if;
  if not use_x_in then
    x_in_internal = x;
  end if;
  if not use_C_in then
    C_in_internal = C;
  end if;
  medium.p = p_in_internal;
  assert(medium.p > Medium.fluidConstants[1].triplePointPressure and medium.p < Medium.fluidConstants[1].criticalPressure,
    "A vapor quality needs a pressure between the triple point and the critical point of the medium");
  // Without a variable for the saturation record, so that tools can differentiate h beside a volume.
  medium.h = (1 - x_in_internal)*Medium.bubbleEnthalpy(Medium.setSat_p(medium.p)) + x_in_internal*Medium.dewEnthalpy(Medium.setSat_p(medium.p));
  ports.C_outflow = fill(C_in_internal, nPorts);
  annotation (defaultComponentName="boundary",
    Icon(coordinateSystem(
        preserveAspectRatio=false,
        extent={{-100,-100},{100,100}}), graphics={
        Ellipse(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillPattern=FillPattern.Sphere,
          fillColor={0,127,255}),
        Line(
          visible=use_p_in,
          points={{-100,80},{-60,80}},
          color={0,0,255}),
        Line(
          visible=use_x_in,
          points={{-100,40},{-92,40}},
          color={0,0,255}),
        Line(
          visible=use_C_in,
          points={{-100,-80},{-60,-80}},
          color={0,0,255}),
        Text(
          visible=use_p_in,
          extent={{-150,134},{-72,94}},
          textColor={0,0,0},
          textString="p"),
        Text(
          visible=use_x_in,
          extent={{-166,34},{-64,-6}},
          textColor={0,0,0},
          textString="x"),
        Text(
          visible=use_C_in,
          extent={{-164,-90},{-62,-130}},
          textColor={0,0,0},
          textString="C")}),
    Documentation(info="<html>
<p>Fluid boundary at a set pressure and vapor quality, for a medium with a liquid and a vapor phase. When the state and the trace substances have an effect, and what to connect, is on the page of <a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions\">BoundaryConditions</a>.</p>
<h4>Use</h4>
<ul>
<li>Choose <code>Medium</code>: the default is water, whatever is connected.</li>
<li><code>x = 0</code> is saturated liquid and <code>x = 1</code> saturated vapor. Values outside this range are allowed and mean subcooled liquid and superheated vapor: the enthalpy <code>h = h_bubble + x*(h_dew - h_bubble)</code> goes on along the same line.</li>
<li>To give the temperature of the saturation instead of the pressure, set <code>p = Medium.saturationPressure(T)</code>, with the medium named in full.</li>
<li>For a subcooling or superheat in kelvin use <a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions.Boundary_pT\">Boundary_pT</a> with <code>T = Medium.saturationTemperature(p) - dT</code> for liquid, or <code>+ dT</code> for vapor.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/BoundaryConditions/Boundary_px.html\">Pressure boundary</a> (web page).</p>
</html>"));
end Boundary_px;
