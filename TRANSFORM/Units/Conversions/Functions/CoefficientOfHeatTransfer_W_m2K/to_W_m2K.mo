within TRANSFORM.Units.Conversions.Functions.CoefficientOfHeatTransfer_W_m2K;
function to_W_m2K
  "Coef. of Heat Transfer: [W/(m2*K)] -> [W/(m2*K)]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a heat transfer coefficient in W/(m2.K) unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_W_m2K;
