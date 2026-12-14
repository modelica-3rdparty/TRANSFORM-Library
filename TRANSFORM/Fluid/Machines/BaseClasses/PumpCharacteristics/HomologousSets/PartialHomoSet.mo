within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.HomologousSets;
partial model PartialHomoSet "Base model for four-quadrant sets as homologous curves"
  parameter Real table_BAN[:,:]
  "Torque beta/alpha^2 over v/alpha, normal pumping";
  parameter Real table_BVN[:,:]
  "Torque beta/v^2 over alpha/v, normal pumping";
  parameter Real table_BAD[:,:]
  "Torque beta/alpha^2 over v/alpha, reverse flow";
  parameter Real table_BVD[:,:]
  "Torque beta/v^2 over alpha/v, reverse flow";
  parameter Real table_BAT[:,:]
  "Torque beta/alpha^2 over v/alpha, turbine";
  parameter Real table_BVT[:,:]
  "Torque beta/v^2 over alpha/v, turbine";
  parameter Real table_BAR[:,:]
  "Torque beta/alpha^2 over v/alpha, reverse rotation";
  parameter Real table_BVR[:,:]
  "Torque beta/v^2 over alpha/v, reverse rotation";
  parameter Real table_HAN[:,:]
  "Head h/alpha^2 over v/alpha, normal pumping";
  parameter Real table_HVN[:,:]
  "Head h/v^2 over alpha/v, normal pumping";
  parameter Real table_HAD[:,:]
  "Head h/alpha^2 over v/alpha, reverse flow";
  parameter Real table_HVD[:,:]
  "Head h/v^2 over alpha/v, reverse flow";
  parameter Real table_HAT[:,:]
  "Head h/alpha^2 over v/alpha, turbine";
  parameter Real table_HVT[:,:]
  "Head h/v^2 over alpha/v, turbine";
  parameter Real table_HAR[:,:]
  "Head h/alpha^2 over v/alpha, reverse rotation";
  parameter Real table_HVR[:,:]
  "Head h/v^2 over alpha/v, reverse rotation";
  parameter Real tCCF=1.0
  "Divisor of the torque tables";
  parameter Real hCCF=1.0
  "Divisor of the head tables";

  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>A four-quadrant pump set as homologous curves, eight tables each for head and torque. The tables over <code>v/alpha</code> hold where the relative flow <code>v</code> is smaller in magnitude than the relative speed <code>alpha</code>, those over <code>alpha/v</code> where it is larger. The sets in this package are those of <code>NondimensionalCurves</code>, where their sources are given.</p>
<h4>Use</h4>
<ul>
<li>For a set of your own, give each table over its whole range: the ratio runs from 0 to 1 for normal pumping and turbine, and from -1 to 0 for reverse flow and reverse rotation.</li>
<li>Set <code>hCCF</code> and <code>tCCF</code> to the last values of <code>table_HAN</code> and <code>table_BAN</code>. Otherwise the pump does not reproduce its rated head or torque.</li>
</ul>
</html>"));
end PartialHomoSet;
