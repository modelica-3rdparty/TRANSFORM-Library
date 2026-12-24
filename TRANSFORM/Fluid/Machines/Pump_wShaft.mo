within TRANSFORM.Fluid.Machines;
model Pump_wShaft
  "Shaft-driven centrifugal pump model with a pressure state"
  extends TRANSFORM.Fluid.Machines.BaseClasses.PartialPump;
  SI.Angle phi(start=0) "Shaft angle";
  SI.AngularVelocity omega "Shaft angular velocity";
  Modelica.Mechanics.Rotational.Interfaces.Flange_a shaft "Shaft driving one pump"
  annotation (Placement(transformation(extent={{-10,70},{10,90}}),
        iconTransformation(extent={{-10,70},{10,90}})));
equation
  phi = shaft.phi;
  omega = der(phi);
  N =max(1e-3, Modelica.Units.Conversions.to_rpm(omega));
  W = omega*shaft.tau;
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
<li>Start the shaft with a speed above zero: the torque is the shaft power over the speed. For a start from rest use <code>Pump_FourQuadrant</code>.</li>
</ul>
</html>"));
end Pump_wShaft;
