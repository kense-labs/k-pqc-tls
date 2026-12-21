---- MODULE Contract ----
\* sync: 8d98702f8db8cbd1b3580c42bcebb7c0fc44ce76
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@8d98702
\* anchor accepted: verification/model.k:5@8d98702
\* anchor post: verification/model.k:5@8d98702
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,5,9,10,13,14,17,18,21,22,25,26,29,30}
Observed == {1,5,9,10,13,14,17,18,21,22,25,26,29,30}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@8d98702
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
