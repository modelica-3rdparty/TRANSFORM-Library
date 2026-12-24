within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency;
model QuadraticCurve_table
  "Quadratic | Points in one table | End values held outside the data"
  extends TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.PartialEfficiencyChar;

  parameter Real table[3,2] = [0,0.0; V_flow_nominal,1.0;1.5*V_flow_nominal,0.5] "Volume flow rate [m3/s] in column 1, efficiency in column 2";

  final parameter SI.VolumeFlowRate[3] V_flow_curve=table[:,1]
    "Volume flow rate for three operating points (single pump)";
  final parameter Real eta_curve[size(table, 1)](each unit="1")=table[:,2]
    "Efficiency at the flow points V_flow_curve";

equation

  // Outside the data the flow is held at the nearest end, so eta holds its end value
  eta = max(0.0,min(1.0,affinityLaw_efficiency*TRANSFORM.Math.quadraticCurve(
    noEvent(min(max(V_flow/affinityLaw_flow, min(V_flow_curve)), max(V_flow_curve))),
    V_flow_curve,
    eta_curve)));

  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The curve of <code>QuadraticCurve</code>, with the points in one table.</p>
</html>"));
end QuadraticCurve_table;
