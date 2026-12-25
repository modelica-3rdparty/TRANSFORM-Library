within TRANSFORM.Units.Conversions.Functions.Concentration_mol_m3;
function from_mol_m3 "Concentration: [mol/m3] -> [mol/m3]"
  extends BaseClasses.from;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a molar concentration in moles per cubic meter unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end from_mol_m3;
