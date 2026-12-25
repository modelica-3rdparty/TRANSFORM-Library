within TRANSFORM.Units.Conversions.Functions.CoefficientOfHeatTransfer_W_m2K;
function to_btu_hrft2degF
  "Coef. of Heat Transfer: [W/(m^2*K)] -> [btu(IT)/(hr*ft^2*F)]"
  extends BaseClasses.to;
algorithm
  y := u/5.678263398;
  annotation (Documentation(info="<html>
<p>Converts a heat transfer coefficient from W/(m2.K) to Btu/(h.ft2.degF): <code>y = u/5.678263398</code>. The Btu is that of the International Table, 1055.05585262 J.</p>
</html>"));
end to_btu_hrft2degF;
