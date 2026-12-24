within TRANSFORM.Icons;
partial record CoefficientOfHeatTransfer "Icon for records of heat transfer coefficients"
  annotation (Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,100}}),
        graphics={Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          textColor={108,88,49},
          extent={{-100,-40},{100,40}},
        fontName="Bernard MT Condensed",
          textString="alpha")}),                      Documentation(info="<html>
<p>Icon of a record of heat transfer coefficients. Extend it to give a class this icon; it adds nothing else.</p>
</html>"));
end CoefficientOfHeatTransfer;
