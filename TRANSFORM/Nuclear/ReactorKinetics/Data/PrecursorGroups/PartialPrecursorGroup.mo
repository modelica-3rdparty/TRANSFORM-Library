within TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups;
partial record PartialPrecursorGroup "Base class for delayed neutron precursor group records"
  extends TRANSFORM.Icons.Record;
  constant String[:] extraPropertiesNames= fill("",0) "Names of precursor groups";
  final constant Integer nC=size(extraPropertiesNames, 1) "# of precursor groups";
  constant Real C_nominal[nC]=fill(1e14, nC) "Nominal values of the concentrations; see the documentation of ReactorKinetics.Data";
  // Data
  parameter SItf.NonDim[nC] alphas "Normalized precursor fractions [betas = alphas*Beta]";
  parameter SItf.NonDim Beta "Effective delayed neutron fraction";
  parameter SItf.InverseTime[nC] lambdas "Decay constants for each precursor group";
  constant Real[nC,nC] parents = fill(0,nC,nC) "# of atoms of the row substance per decay of the column one";
  parameter SI.Energy w_near_decay[nC]=fill(0, nC)
    "Near-field energy released per decay (e.g., beta)";
  parameter SI.Energy w_far_decay[nC]=fill(0, nC)
    "Far-field energy released per decay (e.g., gamma)";
  annotation (defaultComponentName="data",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base class for the data of delayed neutron precursor groups: the effective fraction of delayed neutrons <code>Beta</code>, the share <code>alphas</code> of each group in it and the decay constants <code>lambdas</code>. The fraction of group <code>i</code> is <code>alphas[i]*Beta</code>, so <code>alphas</code> must add up to 1.</p>
<p>If the fraction of each group is known instead, extend <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.PartialPrecursorGroup_betas\">PartialPrecursorGroup_betas</a>. <code>C_nominal</code> is described in <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.Data\">Data</a>.</p>
</html>"));
end PartialPrecursorGroup;
