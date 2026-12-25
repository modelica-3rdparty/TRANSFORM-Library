within TRANSFORM.Units.Conversions.Functions.SpecificHeatAndEntropy_J_kgK;
function to_btu_lbdegF
  "Specific Heat Capacity: [J/(kg*K)] -> [btu(IT)/(lb*degF)]"
  extends BaseClasses.to;
algorithm
  y := u/4186.798188;
  annotation (Documentation(info="<html>
<p>Converts a specific heat capacity or specific entropy from J/(kg.K) to Btu/(lb.degF): <code>y = u/4186.798188</code>. The Btu is that of the International Table, so 1 Btu/(lb.degF) is 4186.8 J/(kg.K), rounded here to 4186.798188.</p>
</html>"));
end to_btu_lbdegF;
