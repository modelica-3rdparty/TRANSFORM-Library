within TRANSFORM.Units.Conversions.Functions.CoefficientOfHeatTransfer_W_m2K;
function from_btu_hrft2degF
  "Coef. of Heat Transfer: [btu(IT)/(hr*ft^2*F)] -> [W/(m^2*K)]"
  extends BaseClasses.from;
algorithm
  y := u*5.678263398;
  annotation (Documentation(info="<html>
<p>Converts a heat transfer coefficient from Btu/(h.ft2.degF) to W/(m2.K): <code>y = u*5.678263398</code>. The Btu is that of the International Table, 1055.05585262 J.</p>
</html>"));
end from_btu_hrft2degF;
