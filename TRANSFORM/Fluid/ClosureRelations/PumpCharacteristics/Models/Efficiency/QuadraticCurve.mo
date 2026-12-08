within TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency;
model QuadraticCurve
  "Quadratic efficiency characteristic curve, held at its end values outside the data"
  extends TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.PartialEfficiencyChar;
  parameter SI.VolumeFlowRate[3] V_flow_curve = {0,V_flow_nominal,1.5*V_flow_nominal}
      "Volume flow rate for three operating points (single pump)";
  parameter Real[3] eta_curve(each unit="1") = {0.0,1.0,0.5} "Efficiency at the three flow points V_flow_curve";
  parameter Boolean useSpeedScaling=false
    "= true: read the curve at the flow scaled to N_nominal (affinity law) and keep eta between 0 and 1"
    annotation (Evaluate=true);
equation
    //eta = homotopy(affinityLaw*TRANSFORM.Math.QuadraticCurve(V_flow, V_flow_curve, eta_curve),
    //dp_start/(rho_start*Modelica.Constants.g_n));
    // Read at the flow scaled to the nominal impeller (affinity law, flow ~ D^n_D) and, with
    // useSpeedScaling, to the nominal speed (flow ~ N). Speed scaling is opt-in: it changes every
    // result at off-nominal speed. Outside the data the flow is held at the nearest end, so eta
    // holds its end value.
    eta = if useSpeedScaling then max(0.0, min(1.0, TRANSFORM.Math.quadraticCurve(noEvent(min(max(
      V_flow/((N/N_nominal)*(diameter/diameter_nominal)^n_D), min(V_flow_curve)), max(V_flow_curve))),
      V_flow_curve, eta_curve))) else TRANSFORM.Math.quadraticCurve(noEvent(min(max(V_flow/(diameter/
      diameter_nominal)^n_D, min(V_flow_curve)), max(V_flow_curve))), V_flow_curve, eta_curve);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Efficiency from the quadratic through the three points (<code>V_flow_curve</code>,
<code>eta_curve</code>); outside the flows of <code>V_flow_curve</code> it holds the value at the
nearest end.</p>
<p>By default the curve is read at the flow scaled to <code>diameter_nominal</code> only, so at another
speed the efficiency is read at the same flow as at <code>N_nominal</code>. With
<code>useSpeedScaling = true</code> the flow is also scaled to <code>N_nominal</code>
(<code>V_flow/(N/N_nominal)</code>, the affinity law: a pump keeps its efficiency at similar operating
points), and <code>eta</code> is kept between 0 and 1.</p>
</html>"));
end QuadraticCurve;
