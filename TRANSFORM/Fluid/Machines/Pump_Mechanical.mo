within TRANSFORM.Fluid.Machines;
model Pump_Mechanical "Shaft-driven centrifugal pump model"
  extends BaseClasses.PartialPump_nom;

  Modelica.Mechanics.Rotational.Interfaces.Flange_a shaft "Shaft driving one pump" annotation (Placement(
        transformation(extent={{-10,50},{10,70}}, rotation=0),
        iconTransformation(extent={{-10,50},{10,70}})));

  SI.Power Q_mech "Shaft power of one pump";
  SI.Angle phi(start=0) "Shaft rotation angle";
  SI.Torque tau "Shaft torque of one pump";
  SI.AngularVelocity omega=N*2*Modelica.Constants.pi/60
    "Shaft angular velocity";

equation

  // Mechanical shaft power
  W = Q_mech;
  Q_mech = omega*tau;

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
<li>Start the shaft with a speed above zero: the torque is the shaft power over the speed. For a start from rest use <code>Pump_FourQuadrant</code>.</li>
</ul>
</html>"));
end Pump_Mechanical;
