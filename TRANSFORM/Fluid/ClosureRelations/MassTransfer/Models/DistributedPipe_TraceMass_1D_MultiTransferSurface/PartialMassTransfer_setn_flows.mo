within TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D_MultiTransferSurface;
partial model PartialMassTransfer_setn_flows "Base model of trace mass convection"
  extends PartialMassTransfer_setC(final flagIdeal=0);
equation
  for i in 1:nMT loop
    for j in 1:nSurfaces loop
      nC_flows[i, j, :] = alphasM[i, j, :] .* surfaceAreas[i, j] .* (Cs_wall[i,
        j, :] - Cs_fluid[i, :]);
    end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of every model in this package except the ideal one: it turns the mass transfer coefficient of the chosen model into the molar flow of each trace substance from the wall into the fluid.</p>
<h4>Equations</h4>
<pre>nC_flows = alphasM*surfaceAreas*(Cs_wall - Cs_fluid)</pre>
<h4>Use</h4>
<ul>
<li>A class that extends this one gives <code>alphasM</code>, for each segment, surface and substance, the mass flow rates <code>m_flows</code>, and the numbers <code>Shs</code>, <code>Res</code> and <code>Scs</code> that <code>PartialMassTransfer_setC</code> declares.</li>
</ul>
</html>"));
end PartialMassTransfer_setn_flows;
