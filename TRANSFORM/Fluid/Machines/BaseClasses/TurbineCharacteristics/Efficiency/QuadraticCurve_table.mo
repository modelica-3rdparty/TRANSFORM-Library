within TRANSFORM.Fluid.Machines.BaseClasses.TurbineCharacteristics.Efficiency;
model QuadraticCurve_table
  "Quadratic efficiency characteristic curve, held at its end values outside the data"
  extends PartialEfficiencyChar;

  parameter Real table[3,2] = [0,0.0; V_flow_nominal,1.0;1.5*V_flow_nominal,0.5] "Nominal curve. column 1 = volume flow rate, column 2 = efficiency";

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
<p>Efficiency from the quadratic through the three points of <code>table</code> (volume flow rate,
efficiency), read at the flow scaled by the affinity laws and kept between 0 and 1; outside the flows
of <code>table</code> it holds the value at the nearest end.</p>
</html>"));
end QuadraticCurve_table;
