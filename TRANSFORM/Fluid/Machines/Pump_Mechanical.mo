within TRANSFORM.Fluid.Machines;
model Pump_Mechanical "Shaft-driven centrifugal pump model"
  // The curves divide by the speed: at rest they are read at 1e-3 rpm, as in the other simple pumps
  extends BaseClasses.PartialPump_nom(N_curves=noEvent(if abs(N) < 1e-3 then 1e-3 else N),
      final torqueFromEfficiency=not use_powerCharacteristic);

  Modelica.Mechanics.Rotational.Interfaces.Flange_a shaft "Shaft driving one pump" annotation (Placement(
        transformation(extent={{-10,50},{10,70}}, rotation=0),
        iconTransformation(extent={{-10,50},{10,70}})));

  SI.Power Q_mech "Shaft power of one pump";
  SI.Angle phi(start=0) "Shaft rotation angle";
  SI.Torque tau "Shaft torque of one pump";
  SI.AngularVelocity omega=N*2*Modelica.Constants.pi/60
    "Shaft angular velocity";

protected
  final parameter SI.AngularVelocity omega_small=0.05*Modelica.Units.Conversions.from_rpm(N_nominal)
    "Shaft speed below which the torque falls to 0; the end of normal running";

equation

  // Mechanical shaft power
  W = Q_mech;
  // Q_mech = omega*tau in normal running; below omega_small the torque falls to 0 with the speed, as in
  // Pump_wShaft
  tau = noEvent(if abs(omega) > omega_small then Q_mech/omega else Q_mech*omega/omega_small^2);

  // Mechanical boundary conditions
  tau = shaft.tau;
  shaft.phi = phi;
  der(phi) = omega;

  annotation (
    defaultComponentName="pump",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The pump of <code>Pump_Controlled</code>, driven through the flange <code>shaft</code> instead of a set point; the speed follows the shaft. With <code>nParallel</code> pumps, the shaft drives one of them. The characteristics are described in <code>Pump_Controlled</code>; the nominal values, the volume, the optional ports and the behavior at zero flow in <code>BaseClasses.PartialPump_Simple</code>.</p>
<h4>Use</h4>
<ul>
<li>Set <code>dp_nominal</code>, <code>m_flow_nominal</code> and <code>d_nominal</code>: by default they follow the start values, so a new start value would change the pump.</li>
<li>The pump is for normal running, see the page of <a href=\"modelica://TRANSFORM.Fluid.Machines\">Fluid.Machines</a>. For a start from rest or a trip use <code>Pump_FourQuadrant</code>.</li>
</ul>
</html>"));
end Pump_Mechanical;
