within TRANSFORM.Nuclear.ReactorKinetics.Functions;
function normalizedShares "Shares with the sum 1 from numbers of which only the ratios count"
  extends TRANSFORM.Icons.Function;
  input SItf.NonDim weights[:] "Numbers in the ratio of the shares, none negative";
  output SItf.NonDim shares[size(weights, 1)] "Shares";
algorithm
  assert(min(weights) >= 0 and sum(weights) > 0, "The shares must not be negative, and one of them has to be above 0.");
  shares := weights/sum(weights);
end normalizedShares;
