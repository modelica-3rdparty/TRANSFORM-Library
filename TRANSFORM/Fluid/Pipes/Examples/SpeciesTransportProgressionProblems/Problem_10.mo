within TRANSFORM.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems;
model Problem_10 "Core | Decay | Multi-species | Decay Chain of the Uranium Isotopes"
  extends TRANSFORM.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems.BaseClasses.PartialProgressionProblemCore(
    nC=9,
    nV=1,
    lambda_i={1.3797E-13,8.947E-14,3.1209E-17,9.3787E-16,1.1885E-06,4.9161E-18,0.00049262,9.1103E-13,
        3.4052E-06},
    C_i_start=fill(
        100,
        nV,
        nC),
    use_PtoD=true,
    parents={{if (j == 3 and k == 8) or (j == 8 and k == 9) or (j == 9 and k == 7) then 1.0 else 0.0
         for k in 1:nC} for j in 1:nC});

  constant Integer iChain[4]={7,9,8,3} "Species of the chain U-239, Np-239, Pu-239, U-235, parents first";
  SItf.ExtraPropertyConcentration C_i_analytical[nV,nC] "Exact solution";

equation

  // Exact solution: each species keeps exp(-lambda*time) of its start amount; in the chain the amounts of the parents add to it (Bateman).
  for j in 1:nV loop
    for i in {1,2,4,5,6} loop
      C_i_analytical[j, i] = C_i_start[j, i]*exp(-lambda_i[i]*time);
    end for;
    for n in 1:4 loop
      C_i_analytical[j, iChain[n]] = sum(C_i_start[j, iChain[i]]*product(lambda_i[iChain[k]] for k in i:n - 1)
        *sum(exp(-lambda_i[iChain[k]]*time)/product(if p == k then 1.0 else lambda_i[iChain[p]] - lambda_i[iChain[k]]
        for p in i:n) for k in i:n) for i in 1:n);
    end for;
  end for;

  connect(pipe.port_b, sensor_C.port_a)
    annotation (Line(points={{-20,0},{30,0}}, color={0,127,255}));
  annotation (experiment(
      StopTime=4320,
      __Dymola_NumberOfIntervals=6000,
      Tolerance=1e-08,
      __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>Nine nuclides in a fluid at rest, each with 100 atoms per m3 at the start: U-233, U-234, U-235, U-236, U-237, U-238, U-239, Pu-239 and Np-239, in this order. U-239 decays to Np-239, this to Pu-239 and this to U-235; the products of the others are not followed. <code>C_i_analytical</code> is the exact solution (Bateman equations) for a constant density; <code>C_i</code> follows it.</p>
</html>"));
end Problem_10;
