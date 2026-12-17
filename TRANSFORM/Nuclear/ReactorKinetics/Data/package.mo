within TRANSFORM.Nuclear.ReactorKinetics;
package Data "Data records for precursors, decay heat and trace substances"
  annotation (Documentation(info="<html>
<p>Data records for the trace substances tracked with reactor kinetics: delayed-neutron precursor groups, fission products, decay heat, tritium and corrosion products.</p>
<h4>Nominal values (<code>C_nominal</code>)</h4>
<p>When a medium takes its <code>C_nominal</code> from these records, volumes and pipes use <code>min(1, C_nominal)</code> as the nominal value of each concentration. This does not change the equations; it sets the error scale of the solver. A value below 1 makes small concentrations accurate, and a value above 1 has no effect.</p>
<p>Most records use a placeholder of 1e14 for every species. Inventories differ by many orders of magnitude between species and components, so where the scaling matters, set <code>C_nominal</code> per species in your own record:</p>
<pre>record MyPrecursorGroups
  extends TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.precursorGroups_6_FLiBeFueledSalt(
    C_nominal={...});
end MyPrecursorGroups;</pre>
</html>"));
end Data;
