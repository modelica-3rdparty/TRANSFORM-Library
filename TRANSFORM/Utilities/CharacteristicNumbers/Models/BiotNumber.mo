within TRANSFORM.Utilities.CharacteristicNumbers.Models;
model BiotNumber "Biot number model with alpha, L and lambda as inputs"
  input SI.CoefficientOfHeatTransfer alpha "Heat transfer coefficient at the surface" annotation(Dialog(group="Inputs"));
  input SI.Length L "Characteristic length" annotation(Dialog(group="Inputs"));
  input SI.ThermalConductivity lambda "Thermal conductivity of the solid" annotation(Dialog(group="Inputs"));
  SItf.NonDim Bi "Biot number";
  Modelica.Blocks.Interfaces.RealOutput y "Biot number as an output signal" annotation (Placement(
        transformation(extent={{100,-10},{120,10}})));
algorithm
  Bi :=alpha*L/lambda;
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
<p>Resistance to heat conduction inside a body over the resistance to heat transfer at its surface, <code>Bi = alpha*L/lambda</code>. A small number means that the body has nearly one temperature.</p>
<h4>Use</h4>
<ul>
<li>The result is proportional to <code>L</code>: take the length that the limit you compare it with is defined for, for example the volume of the body over its surface.</li>
<li><code>lambda</code> is the conductivity of the solid. With that of the fluid the same expression is the Nusselt number.</li>
</ul>
</html>"));
end BiotNumber;
