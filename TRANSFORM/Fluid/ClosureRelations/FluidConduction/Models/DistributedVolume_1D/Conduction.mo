within TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D;
model Conduction "Heat conduction, with an added conductivity"
  extends PartialFluidConduction;
  input SI.ThermalConductivity k_add[nV]=zeros(nV)
    "Added conductivity, e.g., for mixing"
    annotation (Dialog(group="Inputs"));
  SI.ThermalConductivity ks[nV]={Medium.thermalConductivity(states[i]) + k_add[i] for i in 1:nV}
    "Conductivity of the fluid plus the added one";
  SI.Temperature Ts[nV]={Medium.temperature(states[i]) for i in 1:nV}
    "Fluid temperature";
equation
  for i in 1:nV - 1 loop
    Q_flows[i] = (Ts[i] - Ts[i + 1])/(dlengths[i]/(2*ks[i]*crossAreas[i]) +
      dlengths[i + 1]/(2*ks[i + 1]*crossAreas[i + 1]));
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat conduction in the fluid from one volume of a pipe to the next: the conductances of the two half volumes between the centers, in series,</p>
<pre>
Q_flows[i] = (T[i] - T[i+1])/(dz[i]/(2*k[i]*A[i]) + dz[i+1]/(2*k[i+1]*A[i+1]))
</pre>
<p>with the temperature <code>T</code>, length <code>dz</code> and cross-sectional area <code>A</code> of each volume and its conductivity <code>k</code>: that of the fluid at the state of the volume plus <code>k_add</code> (zero by default), an added conductivity for, e.g., mixing. Its values are per volume, as in <code>k_add = fill(10, nV)</code> with the number of volumes for <code>nV</code>.</p>
<ul>
<li>For single-phase fluids. In a two-phase volume the temperature is that of the saturation and the conductivity what the medium gives for the mixture.</li>
<li>The time constant of two neighboring volumes is of the order <code>dz^2*d*cp/k</code>, so very short volumes of a good conductor make the model stiffer.</li>
<li>Each half volume counts with the cross-sectional area of its own volume, also at a sudden change of the area: the spreading of the heat there is not resolved.</li>
<li><code>k_add</code> acts whichever volume is warmer. Mixing that acts only in one direction, e.g., when warm fluid lies below cold fluid, needs a formula of your own.</li>
<li>The medium must provide a thermal conductivity.</li>
</ul>
<p>What happens at the ports, and with flow, is on the page of <a href=\"modelica://TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface\">GenericPipe_MultiTransferSurface</a>.</p>
</html>"));
end Conduction;
