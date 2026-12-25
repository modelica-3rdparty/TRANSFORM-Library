within TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups;
partial record PartialPrecursorGroup_betas
  "Base class for precursor records given by betas, not alphas"

  parameter SItf.NonDim[nC] betas "Delayed neutron fraction of each precursor group";
  extends PartialPrecursorGroup(final alphas = betas/Beta);
  annotation (Documentation(info="<html>
<p>Base class for precursor groups given by the delayed neutron fraction <code>betas</code> of each group. The shares are calculated: <code>alphas = betas/Beta</code>. Give <code>Beta</code> the sum of <code>betas</code>; otherwise the shares do not add up to 1.</p>
</html>"));
end PartialPrecursorGroup_betas;
