within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves;
partial model PartialNonDimCurve "Base model for four-quadrant sets in the Suter form"
  parameter Real table_h[:,:]
    "Angle theta in column 1, h/(alpha^2 + v^2) in column 2";
  parameter Real table_beta[:,:]
    "Angle theta in column 1, beta/(alpha^2 + v^2) in column 2";
  parameter Real tCCF = 1.0
    "Divisor of the torque table";
  parameter Real hCCF = 1.0
    "Divisor of the head table";
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>A four-quadrant pump set in the Suter form: the relative head <code>h</code> and torque <code>beta</code> over <code>alpha^2 + v^2</code>, as tables over the angle <code>theta = pi + atan2(v, alpha)</code>, where <code>v</code> is the relative flow and <code>alpha</code> the relative speed. From 0 to 2*pi the quadrants are turbine, reverse flow at forward speed, normal pumping, and reverse rotation with forward flow.</p>
<h4>Use</h4>
<ul>
<li>For a set of your own, extend this model with both tables from 0 to 2*pi and equal values at the two ends.</li>
<li>If a table is not 0.5 at <code>theta = 5*pi/4</code>, the rated point, set <code>hCCF</code> or <code>tCCF</code> to twice its value there. Otherwise the pump does not reproduce its rated head or torque.</li>
</ul>
</html>"));
end PartialNonDimCurve;
