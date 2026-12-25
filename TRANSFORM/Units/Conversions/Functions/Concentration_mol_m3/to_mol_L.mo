within TRANSFORM.Units.Conversions.Functions.Concentration_mol_m3;
function to_mol_L "Concentration: [mol/m3] -> [mol/L]"
  extends BaseClasses.to;
algorithm
  y := u/1000;
  annotation (Documentation(info="<html>
<p>Converts a molar concentration from moles per cubic meter to moles per liter: <code>y = u/1000</code>.</p>
</html>"));
end to_mol_L;
