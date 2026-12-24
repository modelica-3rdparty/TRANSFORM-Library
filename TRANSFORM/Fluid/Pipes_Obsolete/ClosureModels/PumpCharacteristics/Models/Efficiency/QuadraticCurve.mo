within TRANSFORM.Fluid.Pipes_Obsolete.ClosureModels.PumpCharacteristics.Models.Efficiency;
model QuadraticCurve
  "Quadratic efficiency characteristic curve, including linear extrapolation"
  extends TRANSFORM.Fluid.Pipes_Obsolete.ClosureModels.PumpCharacteristics.Models.Efficiency.PartialEfficiencyChar;
  parameter SI.VolumeFlowRate[3] V_flow_curve = {0,V_flow_nominal,1.5*V_flow_nominal}
      "Volume flow rate for three operating points (single pump)";
  parameter Real[3] eta_curve(each unit="1") = {0.0,1.0,0.75}
    "Efficiency at the three flow points V_flow_curve; by default highest at V_flow_nominal";
equation
    //eta = homotopy(affinityLaw*Functions.Flow.head_quadraticCurve(V_flow, V_flow_curve, eta_curve),
    //dp_start/(rho_start*Modelica.Constants.g_n));
    eta = Functions.Head.head_quadraticCurve(V_flow, V_flow_curve, eta_curve);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end QuadraticCurve;
