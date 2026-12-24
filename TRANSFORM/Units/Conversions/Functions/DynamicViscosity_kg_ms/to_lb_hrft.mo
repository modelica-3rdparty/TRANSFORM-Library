within TRANSFORM.Units.Conversions.Functions.DynamicViscosity_kg_ms;
function to_lb_hrft
  "Dynamic Viscosity: [kg/(m*s)] -> [lb/(ft*hr)]"
  extends BaseClasses.from;
algorithm
  y := u/0.453592*(12*0.0254*60^2);
  annotation (Documentation(info="<html>
<p>Converts a dynamic viscosity from kg/(m.s) (= Pa.s) to pounds (mass) per hour and foot: <code>y = u*3600*0.3048/0.453592</code>. The pound is the avoirdupois pound of 0.45359237 kg, rounded here to 0.453592 kg.</p>
</html>"));
end to_lb_hrft;
