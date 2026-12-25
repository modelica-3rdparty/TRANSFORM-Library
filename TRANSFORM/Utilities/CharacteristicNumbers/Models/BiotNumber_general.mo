within TRANSFORM.Utilities.CharacteristicNumbers.Models;
model BiotNumber_general "Biot number model with thermal resistances as inputs"
  parameter Boolean use_R_cond_int = false "= true to set R_cond_int, false to set L, lambda and area";
  input SI.ThermalResistance R_conv "Convective resistance at the surface" annotation(Dialog(group="Inputs"));
  input SI.Length L "Length of the conduction path" annotation(Dialog(group="Inputs",enable = not use_R_cond_int));
  input SI.ThermalConductivity lambda "Thermal conductivity of the solid" annotation(Dialog(group="Inputs",enable = not use_R_cond_int));
  input SI.Area surfaceArea "Heat transfer surface area" annotation(Dialog(group="Inputs",enable = not use_R_cond_int));
  input SI.ThermalResistance R_cond_int = L/(lambda*surfaceArea) "Conduction resistance inside the solid" annotation(Dialog(group="Inputs",enable = use_R_cond_int));
  SItf.NonDim Bi "Biot number";
  Modelica.Blocks.Interfaces.RealOutput y "Biot number as an output signal" annotation (Placement(
        transformation(extent={{100,-10},{120,10}})));
algorithm
  Bi :=R_cond_int/R_conv;
  y:=Bi;
  annotation (defaultComponentName="biotNumber",
Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{20,40},{100,-40}},
          lineColor={0,0,0},
          fillColor={215,215,215},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{20,26},{100,-26}},
          textColor={0,0,0},
          textString="Bi"),
        Text(
          extent={{-80,92},{200,52}},
          textString="%name",
          textColor={0,0,255})}),                                Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Biot number from thermal resistances, <code>Bi = R_cond_int/R_conv</code>. Use it when the surface resistance is known as a whole, for example with radiation or fins; <a href=\"modelica://TRANSFORM.Utilities.CharacteristicNumbers.Models.BiotNumber\">BiotNumber</a> takes a heat transfer coefficient.</p>
<h4>Equations</h4>
<pre>R_cond_int = L/(lambda*surfaceArea)</pre>
<h4>Use</h4>
<ul>
<li>Both resistances must belong to the same area.</li>
<li>With <code>use_R_cond_int = true</code> set <code>R_cond_int</code>. The inputs <code>L</code>, <code>lambda</code> and <code>surfaceArea</code> still need a value, which is not used.</li>
</ul>
</html>"));
end BiotNumber_general;
