within TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency;
model QuadraticCurve
  "Quadratic efficiency characteristic curve, including linear extrapolation"
  extends TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.PartialEfficiencyChar;
  parameter SI.VolumeFlowRate[3] V_flow_curve = {0,V_flow_nominal,1.5*V_flow_nominal}
      "Volume flow rate for three operating points (single pump)";
  parameter Real[3] eta_curve(each unit="1") = {0.0,1.0,0.5} "Efficiency at the three flow points V_flow_curve";
equation
    //eta = homotopy(affinityLaw*TRANSFORM.Math.QuadraticCurve(V_flow, V_flow_curve, eta_curve),
    //dp_start/(rho_start*Modelica.Constants.g_n));
    // Read at the flow scaled to the nominal impeller (affinity law, flow ~ D^n_D). Not scaled by
    // speed: that would change every result at off-nominal speed.
    eta = TRANSFORM.Math.quadraticCurve(V_flow/(diameter/diameter_nominal)^n_D, V_flow_curve, eta_curve);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end QuadraticCurve;
