within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
model Alphas "User specified | Heat transfer coefficient alpha"
  extends PartialSinglePhase;
  input SI.CoefficientOfHeatTransfer alpha0=0 "Coefficient of heat transfer"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer alphas0[nHT,nSurfaces]=fill(alpha0, nHT, nSurfaces)
    "Coefficient of heat transfer per segment and surface, if non-uniform" annotation (Dialog(group="Inputs"));
equation
  for i in 1:nHT loop
    for j in 1:nSurfaces loop
      alphas[i,j] = alphas0[i,j];
      Nus[i,j] =alphas[i, j]*dimensions[i]/mediaProps[i].lambda;
    end for;
  end for;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat transfer with a coefficient that you give, one for all or one for each segment and surface. It does not depend on the flow.</p>
<h4>Use</h4>
<ul>
<li>Set <code>alpha0</code> or <code>alphas0</code>: with the default, no heat passes.</li>
<li>The Nusselt number is only reported. It is based on the characteristic dimension of the geometry.</li>
</ul>
</html>"));
end Alphas;
