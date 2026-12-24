within TRANSFORM.Icons;
partial record NusseltNumber "Icon for records of Nusselt numbers"
  annotation (Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,100}}),
        graphics={Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          textColor={108,88,49},
          extent={{-90,-90},{90,90}},
        fontName="Bernard MT Condensed",
          textString="Nu")}),                         Documentation(info="<html>
<p>Icon of a record of Nusselt numbers. Extend it to give a class this icon; it adds nothing else.</p>
</html>"));
end NusseltNumber;
