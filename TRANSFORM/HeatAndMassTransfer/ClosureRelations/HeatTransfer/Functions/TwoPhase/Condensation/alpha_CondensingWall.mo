within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation;
function alpha_CondensingWall "Coefficient at a wall that condenses vapor where it is colder than saturation"
  input SI.CoefficientOfHeatTransfer alpha "Coefficient at a wall that is not colder than saturation";
  input SI.CoefficientOfHeatTransfer alpha_condensation "Coefficient of condensation, for T_sat - T_wall";
  input SI.CoefficientOfHeatTransfer alpha_vapor "Coefficient of the vapor";
  input SI.Temperature T_fluid "Fluid temperature";
  input SI.Temperature T_sat "Saturation temperature";
  input SI.Temperature T_wall "Wall temperature";
  input Real p_reduced "Pressure over critical pressure";
  output SI.CoefficientOfHeatTransfer alpha_wall "Coefficient of heat transfer, for T_fluid - T_wall";
protected
  Real cold "1 where the wall condenses vapor, else 0";
  SI.Temperature T "Fluid temperature, at least that of saturation";
algorithm
  cold := TRANSFORM.Math.spliceTanh(
    1,
    0,
    T_sat - T_wall - 1,
    1)*TRANSFORM.Math.spliceTanh(
    1,
    0,
    0.98 - p_reduced,
    0.02);
  T := max(T_fluid, T_sat);
  alpha_wall := cold*(alpha_condensation*max(0, T_sat - T_wall) + alpha_vapor*(T - T_sat))/max(1e-3, T - T_wall) + (1 - cold)*alpha;
  annotation (Documentation(info="<html>
<p>Changes from the coefficient <code>alpha</code> of a warm wall to condensation, while the wall falls from 0 to 2 K below saturation. A wall colder than saturation is covered by a film of liquid, whether the vapor in the middle of the flow is wet, dry or superheated. The film passes <code>alpha_condensation*(T_sat - T_wall)</code>, and superheated vapor adds <code>alpha_vapor*(T_fluid - T_sat)</code>. The sum is given as a coefficient for <code>T_fluid - T_wall</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For liquid below saturation it gives <code>alpha_condensation</code>: pass a value that has changed to the coefficient of the liquid there.</li>
<li>From 0.96 to 1 of the critical pressure condensation fades out; above it <code>alpha</code> acts alone.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/TwoPhase/Condensation/alpha_CondensingWall.html\">Condensation in a tube</a> (web page).</p>
</html>"));
end alpha_CondensingWall;
