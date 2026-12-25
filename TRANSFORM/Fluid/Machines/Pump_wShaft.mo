within TRANSFORM.Fluid.Machines;
model Pump_wShaft
  "Shaft-driven centrifugal pump model with a pressure state"
  extends TRANSFORM.Fluid.Machines.BaseClasses.PartialPump(final torqueFromEfficiency=not
        use_powerCharacteristic);
  SI.Angle phi(start=0) "Shaft angle";
  SI.AngularVelocity omega "Shaft angular velocity";
  Modelica.Mechanics.Rotational.Interfaces.Flange_a shaft "Shaft driving one pump"
  annotation (Placement(transformation(extent={{-10,70},{10,90}}),
        iconTransformation(extent={{-10,70},{10,90}})));
protected
  final parameter SI.AngularVelocity omega_small=0.05*Modelica.Units.Conversions.from_rpm(N_nominal)
    "Shaft speed below which the torque falls to 0; the end of normal running";
equation
  phi = shaft.phi;
  omega = der(phi);
  N =max(1e-3, Modelica.Units.Conversions.to_rpm(omega));
  // W = omega*tau in normal running. Below omega_small the torque falls to 0 with the speed, so that a shaft
  // can start from rest. A much smaller omega_small would not do: W/omega would then hold or throw the shaft
  // near zero speed whenever fluid flows, and a stiff solver can stay at the balance point there
  shaft.tau = noEvent(if abs(omega) > omega_small then W/omega else W*omega/omega_small^2);
  annotation (defaultComponentName="pump",
    Icon(coordinateSystem(preserveAspectRatio=true,  extent={{-100,-100},{100,
            100}}), graphics={
        Rectangle(
          extent={{-11,6},{11,-6}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={160,160,164},
          origin={0,70},
          rotation=-90)}),
    Documentation(info="<html>
<p>A centrifugal pump driven through the flange <code>shaft</code>; the speed follows the shaft. With <code>nParallel</code> pumps, the shaft drives one of them. Its characteristics, volume and behavior at zero flow are described in <code>BaseClasses.PartialPump</code>.</p>
<h4>Use</h4>
<ul>
<li>Set <code>d_nominal</code>: by default it is the density of the start values, so a new start value would change the pump.</li>
<li>The pump is for normal running, see the page of <a href=\"modelica://TRANSFORM.Fluid.Machines\">Fluid.Machines</a>. For a start from rest or a trip use <code>Pump_FourQuadrant</code>.</li>
</ul>
</html>"));
end Pump_wShaft;
