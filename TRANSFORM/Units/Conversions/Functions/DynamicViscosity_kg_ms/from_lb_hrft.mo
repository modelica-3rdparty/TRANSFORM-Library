within TRANSFORM.Units.Conversions.Functions.DynamicViscosity_kg_ms;
function from_lb_hrft "Dynamic Viscosity: [lb/(ft*hr)] -> [kg/(m*s)]"
  extends BaseClasses.from;
algorithm
  y := u*0.453592/(12*0.0254*60^2);
  annotation (Documentation(info="<html>
<p>Converts a dynamic viscosity from pounds (mass) per hour and foot to kg/(m.s) (= Pa.s): <code>y = u*0.453592/(3600*0.3048)</code>. The pound is the avoirdupois pound of 0.45359237 kg, rounded here to 0.453592 kg.</p>
</html>"));
end from_lb_hrft;
