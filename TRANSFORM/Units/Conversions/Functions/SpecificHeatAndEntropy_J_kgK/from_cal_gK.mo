within TRANSFORM.Units.Conversions.Functions.SpecificHeatAndEntropy_J_kgK;
function from_cal_gK
  "Specific Heat Capacity: [cal(IT)/(g*K)] -> [J/(kg*K)]"
  extends BaseClasses.from;
algorithm
  y := u*4186.798188;
  annotation (Documentation(info="<html>
<p>Converts a specific heat capacity or specific entropy from cal/(g.K) to J/(kg.K): <code>y = u*4186.798188</code>. The calorie is that of the International Table, 4.1868 J, so 1 cal/(g.K) is 4186.8 J/(kg.K), rounded here to 4186.798188. With data in thermochemical calories (4.184 J) the result is 0.07 % too high.</p>
</html>"));
end from_cal_gK;
