within TRANSFORM.Electrical.Sources;
model PowerSource "Boundary that delivers a given active power"
parameter Boolean use_port = false "= true to take the power from W_input, false from W" annotation(choices(checkBox=true));
parameter SI.Power W = 0 "Power out of the port with use_port = false";
  Interfaces.ElectricalPowerPort_Flow port "Electrical port"
    annotation (Placement(transformation(extent={{90,-10},{110,10}})));
  Modelica.Blocks.Interfaces.RealInput W_input(unit="W") if use_port "Power out of the port with use_port = true" annotation (Placement(transformation(
          extent={{-140,-20},{-100,20}}), iconTransformation(extent={{-140,-20},
            {-100,20}})));
protected
  Modelica.Blocks.Interfaces.RealInput W_internal(unit="W");
equation
  connect(W_internal,W_input);
  if not use_port then
    W_internal = W;
  end if;
  port.W + W_internal = 0;
   annotation (defaultComponentName="boundary",
   Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Text(
          extent={{-150,106},{150,146}},
          textColor={238,46,47},
          textString="%name"),
        Polygon(
          points={{-110,86},{-110,86}},
          lineColor={0,0,0},
          fillColor={0,0,209},
          fillPattern=FillPattern.Solid),
        Bitmap(extent={{-100,-100},{100,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/PowerSource.jpg")}),
                                                                  Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Boundary that delivers a given active power at any frequency; a negative power makes it a load. The frequency at the port comes from the component it is connected to.</p>
</html>"));
end PowerSource;
