---- MODULE Contract ----
\* sync: c304c82c35c57a05b4c93be62659cc6c4ac7dccf
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:6@c304c82
\* anchor accepted: verification/model.k:6@c304c82
\* anchor post: verification/model.k:6@c304c82
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,8,10,14,16,18,20,22,24}
Observed == {2,8,10,14,16,18,20,22,24}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:6@c304c82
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
