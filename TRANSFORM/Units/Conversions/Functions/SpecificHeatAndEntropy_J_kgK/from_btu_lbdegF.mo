within TRANSFORM.Units.Conversions.Functions.SpecificHeatAndEntropy_J_kgK;
function from_btu_lbdegF
  "Specific Heat Capacity: [btu(IT)/(lb*degF)] -> [J/(kg*K)]"
  extends BaseClasses.from;
algorithm
  y := u*4186.798188;
  annotation (Documentation(info="<html>
<p>Converts a specific heat capacity or specific entropy from Btu/(lb.degF) to J/(kg.K): <code>y = u*4186.798188</code>. The Btu is that of the International Table, so 1 Btu/(lb.degF) is 4186.8 J/(kg.K), rounded here to 4186.798188.</p>
</html>"));
end from_btu_lbdegF;
