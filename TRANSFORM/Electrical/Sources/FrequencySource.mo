within TRANSFORM.Electrical.Sources;
model FrequencySource "Boundary that sets the frequency and takes any power"
parameter Boolean use_port = false "= true to take the frequency from f_input, false from f" annotation(choices(checkBox=true));
parameter SI.Frequency f = 60 "Frequency with use_port = false";
  Interfaces.ElectricalPowerPort_State port "Electrical port"
    annotation (Placement(transformation(extent={{90,-10},{110,10}})));
  Modelica.Blocks.Interfaces.RealInput f_input(unit="1/s") if use_port "Frequency with use_port = true" annotation (Placement(transformation(
          extent={{-140,-20},{-100,20}}), iconTransformation(extent={{-140,-20},
            {-100,20}})));
protected
  Modelica.Blocks.Interfaces.RealInput f_internal(unit="1/s");
equation
  connect(f_internal,f_input);
  if not use_port then
    f_internal = f;
  end if;
  port.f = f_internal;
   annotation (defaultComponentName="boundary",
Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Text(
          extent={{-150,106},{150,146}},
          textColor={238,46,47},
          textString="%name"), Bitmap(extent={{-100,-100},{100,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/FrequencySource.jpg")}),
                                                                  Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Boundary at a given frequency that takes up or delivers any amount of power, as a very large grid does. <code>port.W</code> is positive while the boundary receives power.</p>
<h4>Use</h4>
<ul>
<li>Connect it to components that set the power, not to a second component that sets the frequency.</li>
</ul>
</html>"));
end FrequencySource;
