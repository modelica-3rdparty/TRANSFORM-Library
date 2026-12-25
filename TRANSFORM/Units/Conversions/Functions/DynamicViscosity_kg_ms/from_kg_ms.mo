within TRANSFORM.Units.Conversions.Functions.DynamicViscosity_kg_ms;
function from_kg_ms "Dynamic Viscosity: [kg/(m*s)] -> [kg/(m*s)]"
  extends BaseClasses.from;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a dynamic viscosity in kg/(m.s) (= Pa.s) unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end from_kg_ms;
