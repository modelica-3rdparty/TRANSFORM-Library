within TRANSFORM.Blocks;
block RealExpression
  "Signal from a connector as the variable y"
  Modelica.Blocks.Interfaces.RealInput u "Signal to be used as y"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));
  Real y = u "Value of the signal, for use in expressions";
  annotation (Icon(coordinateSystem(
        preserveAspectRatio=false,
        extent={{-100,-100},{100,100}}), graphics={
        Rectangle(
          extent={{-100,40},{100,-40}},
          lineColor={0,0,0},
          lineThickness=5,
          fillColor={196,235,205},
          fillPattern=FillPattern.Solid,
          borderPattern=BorderPattern.Raised),
        Text(
          extent={{-96,15},{96,-15}},
          textColor={0,0,0},
          textString="%u"),
        Text(
          extent={{-150,90},{140,50}},
          textString="%name",
          textColor={0,0,255})}),
    Documentation(info="<html>
<p>Takes a signal from a connector into the variable <code>y</code>, so that the value of an input can refer to it by name. It is the reverse of <a href=\"modelica://Modelica.Blocks.Sources.RealExpression\">Modelica.Blocks.Sources.RealExpression</a>, which brings an expression to a connector.</p>
</html>"));
end RealExpression;
