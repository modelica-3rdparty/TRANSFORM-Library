within TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency;
model eta_Variable "Variable | eta_nominal times the input alpha"
  extends TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency.Partial_eta;
  input SI.Efficiency alpha = 1.0 "Factor on eta_nominal" annotation(Dialog(group="Inputs"));
equation
  eta = eta_nominal*alpha;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end eta_Variable;
