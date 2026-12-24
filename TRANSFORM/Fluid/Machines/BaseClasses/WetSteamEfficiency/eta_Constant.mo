within TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency;
model eta_Constant "Constant | eta_nominal at any quality"
  extends TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency.Partial_eta;
equation
  eta = eta_nominal;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The isentropic efficiency is <code>eta_nominal</code>, whatever the moisture of the steam. For a turbine that works in wet steam, <code>eta_Baumann</code> lowers it with the moisture.</p>
</html>"));
end eta_Constant;
