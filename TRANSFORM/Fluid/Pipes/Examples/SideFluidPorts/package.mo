within TRANSFORM.Fluid.Pipes.Examples;
package SideFluidPorts "Tests of the side fluid ports of GenericPipe_MultiTransferSurface and GenericPipe_withWall"
  extends TRANSFORM.Icons.ExamplesPackage;
  annotation (Documentation(info="<html>
<p>Fluid injected into and drawn off single volumes of a pipe through its side fluid ports (<code>iVs</code>, the volume of each port). The examples check that mass, energy, species and trace substances close over the pipe's ports, that the steady outlet state is the flow-weighted mix of what entered, computed from the parameters, that the side flows of <code>nParallel</code> pipes are those of all of them together, that each side port carries the pressure of its own volume, and that two side ports on one volume exchange fluid only through that volume.</p>
</html>"));
end SideFluidPorts;
