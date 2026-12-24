within TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency;
model eta_Variable "Variable | eta_nominal times the input alpha"
  extends TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency.Partial_eta;
  input SI.Efficiency alpha = 1.0 "Factor on eta_nominal" annotation(Dialog(group="Inputs"));
equation
  eta = eta_nominal*alpha;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>An isentropic efficiency that changes during the run, for example with the load:</p>
<h4>Equations</h4>
<pre>eta = eta_nominal*alpha</pre>
<h4>Use</h4>
<ul>
<li>Give <code>alpha</code> as an expression of the model that contains the turbine. The moisture of the steam is not taken into account unless <code>alpha</code> does so.</li>
</ul>
</html>"));
end eta_Variable;
