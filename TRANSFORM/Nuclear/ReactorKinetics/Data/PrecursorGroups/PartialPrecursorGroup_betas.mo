within TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups;
partial record PartialPrecursorGroup_betas
  "Base class for precursor records given by betas, not alphas"

  parameter SItf.NonDim[nC] betas "Delayed neutron fraction of each precursor group";
  extends PartialPrecursorGroup(final alphas = betas/Beta);

end PartialPrecursorGroup_betas;
