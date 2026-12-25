within TRANSFORM.Utilities.CharacteristicNumbers.Models;
model LumpedHeatTimeConstant "Time constant of a body with one temperature, as a model"
  parameter Boolean use_C = false "= true to set C, false to set d, cp and V";
  input SI.ThermalResistance R "Thermal resistance between the body and its surroundings" annotation(Dialog(group="Inputs"));
  input SI.Density d "Density" annotation(Dialog(group="Inputs",enable = not use_C));
  input SI.SpecificHeatCapacity cp "Specific heat capacity" annotation(Dialog(group="Inputs",enable = not use_C));
  input SI.Volume V "Volume of the body" annotation(Dialog(group="Inputs",enable = not use_C));
  input SI.HeatCapacity C = d*V*cp "Heat capacity of the body" annotation(Dialog(group="Inputs",enable = use_C));
  SI.Time tau "Time constant";
  Modelica.Blocks.Interfaces.RealOutput y "Time constant as an output signal" annotation (Placement(
        transformation(extent={{100,-10},{120,10}})));
algorithm
  tau := R*C;
  y:=tau;
  annotation (defaultComponentName="tau_lumped",
  Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{20,40},{100,-40}},
          lineColor={0,0,0},
          fillColor={215,215,215},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{20,26},{100,-24}},
          textColor={0,0,0},
          textString="tau"),
        Text(
          extent={{-80,92},{200,52}},
          textString="%name",
          textColor={0,0,255})}),                    Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Time constant of a body with one temperature that exchanges heat through the resistance <code>R</code>, <code>tau = R*C</code>. After this time a step in the surroundings has made 63 % of its change in the body.</p>
<h4>Equations</h4>
<pre>C = d*cp*V</pre>
<h4>Use</h4>
<ul>
<li>With <code>use_C = true</code> set <code>C</code>. The inputs <code>d</code>, <code>cp</code> and <code>V</code> still need a value, which is not used.</li>
</ul>
</html>"));
end LumpedHeatTimeConstant;
