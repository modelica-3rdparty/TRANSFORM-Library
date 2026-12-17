within TRANSFORM.Fluid.FittingsAndResistances;
model Buoyancy_specifyFriction "Buoyancy-driven flow model, user specified friction factor"
  extends BaseClasses.PartialResistancenew;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  input SI.Length dimension = 1 "Characteristic dimension" annotation(Dialog(group="Inputs"));
  input SI.Length length = 1 "Characteristic length" annotation(Dialog(group="Inputs"));
  input SI.Angle angle = 0 "Angle from the horizontal (-pi/2 < x < pi/2)" annotation(Dialog(group="Inputs"));
  input SItf.NonDim f = 0.01 "Friction factor" annotation(Dialog(group="Inputs"));
  input SItf.NonDim K = 0 "Minor loss coefficient" annotation(Dialog(group="Inputs"));
  input SI.Acceleration g_n = systemTF.g_n "Gravitational acceleration, from systemTF unless set here" annotation(Dialog(group="Inputs"));
  SI.Length dheight = length*sin(angle) "Height(port_b) - Height(port_a)";
  SI.Density d_delta = Medium.density(state_b)-Medium.density(state_a) "Density at port_b minus density at port_a";
equation
  m_flow = sqrt(2*Medium.density(state)*(0.25*Modelica.Constants.pi*dimension^2)^2*g_n*dheight*abs(d_delta)/(f*length/dimension+K))*noEvent(if d_delta >= 0 then +1 else -1);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Rectangle(
          extent={{-80,60},{80,-60}},
          lineColor={28,108,200},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid)}),                      Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Flow through an inclined passage that is driven only by the density difference between its ends. The pressures at the ports do not drive it. Connect <code>port_a</code> at the lower end: the flow goes up, from <code>port_a</code> to <code>port_b</code>, while the fluid at <code>port_b</code> is denser.</p>
<h4>Equations</h4>
<p><code>(f*length/dimension + K)*v^2/2 = g_n*dheight*(d_b - d_a)/d</code>, with the velocity <code>v</code> and the density <code>d</code> of the moving fluid.</p>
</html>"));
end Buoyancy_specifyFriction;
