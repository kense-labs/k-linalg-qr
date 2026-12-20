---- MODULE Contract ----
\* sync: 4cfb62ba7f15cf0e02ba66b8caf4dbbabd680517
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:6@4cfb62b
\* anchor accepted: verification/model.k:6@4cfb62b
\* anchor post: verification/model.k:6@4cfb62b
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,8,10,14,16,18,20,22,24}
Observed == {2,8,10,14,16,18,20,22,24}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:6@4cfb62b
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
