within TRANSFORM.Units.Conversions.Models;
model Conversion "Convert a signal with a unit conversion function"
  parameter Boolean use_port=true "=true then use input port"
    annotation (Evaluate=true, choices(checkBox=true));
  input Real val=0.0 "Value to be converted"
    annotation (Dialog(group="Inputs", enable=not use_port));
  replaceable function convert =
      SItf.Conversions.Functions.BaseClasses.PartialConversion
    "Define conversion" annotation (choicesAllMatching=true);
  parameter Real k = 1 "Factor on the converted value, y = k*convert(u)";
  Modelica.Blocks.Interfaces.RealInput u if use_port annotation (Placement(
        transformation(extent={{-140,-20},{-100,20}}),
                                                     iconTransformation(extent={{-140,
            -20},{-100,20}})));
  Modelica.Blocks.Interfaces.RealOutput y
    annotation (Placement(transformation(extent={{100,-20},{140,20}})));
  parameter Boolean showName = true "= true to show the component name on the icon" annotation(Dialog(tab="Visualization"));
protected
  Modelica.Blocks.Interfaces.RealInput u_int;
equation
  connect(u_int, u);
  if not use_port then
    u_int = val;
  end if;
  y = k*convert(u_int);
  annotation (defaultComponentName="conversion",Documentation(info="<html>
<p>Converts a signal, or the value <code>val</code> if there is no input port, from one unit to another with a function of <a href=\"modelica://TRANSFORM.Units.Conversions.Functions\">Functions</a>: <code>y = k*convert(u)</code>.</p>
<h4>Use</h4>
<p>Choose <code>convert</code>, for example <code>redeclare function convert = TRANSFORM.Units.Conversions.Functions.Temperature_K.to_degC</code>. Without a choice the model does not translate. The list holds the functions of all quantities in both directions, and as the signals have no unit, no check finds a wrong one. The factor <code>k</code> comes after an offset such as that of degrees Celsius.</p>
</html>"),Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},
            {100,100}}), graphics={
        Rectangle(
          extent={{-98,40},{100,-40}},
          lineColor={191,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Line(points={{-90,0},{30,0}}, color={191,0,0}),
        Polygon(
          points={{90,0},{30,20},{30,-20},{90,0}},
          lineColor={191,0,0},
          fillColor={191,0,0},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-149,82},{151,42}},
          textColor={0,0,0},
          textString="%name",
          visible=showName)}));
end Conversion;
