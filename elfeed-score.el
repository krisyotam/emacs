;;; elfeed-score.el --- Scoring rules for elfeed -*- lexical-binding: t; -*-
;;
;; Scoring rules for ranking papers by research interest.
;; Higher scores = more relevant papers shown first.
;;
;; Research Areas:
;;   1. LLMs & AI (PRIMARY) - training, alignment, advances
;;   2. Marine Biology - cetaceans, orcas, migration, acoustics
;;   3. Pedagogy - STEAM and mathematics education

((version 10)

 ;; ============================================================================
 ;; TITLE SCORING
 ;; ============================================================================
 ("title"

  ;; ----------------------------------------
  ;; LLMs & AI (PRIMARY FOCUS) - High scores
  ;; ----------------------------------------
  ;; Core LLM topics
  (:text "large language model" :value 300 :type s)
   (:text "LLM" :value 300 :type s)
   (:text "GPT" :value 250 :type s)
   (:text "transformer" :value 250 :type s)
   (:text "attention mechanism" :value 200 :type s)
   (:text "BERT" :value 150 :type s)
   (:text "language model" :value 200 :type s)
   ;; Training methods
   (:text "fine-tuning" :value 250 :type s)
   (:text "fine tuning" :value 250 :type s)
   (:text "pretraining" :value 200 :type s)
   (:text "pre-training" :value 200 :type s)
   (:text "training dynamics" :value 200 :type s)
   (:text "scaling law" :value 250 :type s)
   (:text "emergent" :value 200 :type s)
   (:text "in-context learning" :value 250 :type s)
   (:text "few-shot" :value 200 :type s)
   (:text "zero-shot" :value 200 :type s)
   (:text "prompt" :value 180 :type s)
   (:text "instruction tuning" :value 250 :type s)
   (:text "RLHF" :value 300 :type s)
   (:text "reinforcement learning from human feedback" :value 300 :type s)
   ;; Alignment & Safety
   (:text "alignment" :value 300 :type s)
   (:text "AI safety" :value 300 :type s)
   (:text "AI alignment" :value 350 :type s)
   (:text "constitutional AI" :value 300 :type s)
   (:text "harmlessness" :value 250 :type s)
   (:text "helpfulness" :value 200 :type s)
   (:text "jailbreak" :value 200 :type s)
   (:text "red teaming" :value 200 :type s)
   (:text "interpretability" :value 250 :type s)
   (:text "mechanistic interpretability" :value 300 :type s)
   (:text "explainability" :value 200 :type s)
   ;; Architecture advances
   (:text "mixture of experts" :value 200 :type s)
   (:text "MoE" :value 200 :type s)
   (:text "state space model" :value 200 :type s)
   (:text "Mamba" :value 250 :type s)
   (:text "retrieval augmented" :value 200 :type s)
   (:text "RAG" :value 200 :type s)
   (:text "chain of thought" :value 250 :type s)
   (:text "reasoning" :value 200 :type s)
   (:text "multimodal" :value 180 :type s)

   ;; ----------------------------------------
   ;; Marine Biology - Cetaceans & Acoustics
   ;; ----------------------------------------
   (:text "cetacean" :value 300 :type s)
   (:text "whale" :value 250 :type s)
   (:text "orca" :value 350 :type s)
   (:text "killer whale" :value 350 :type s)
   (:text "dolphin" :value 250 :type s)
   (:text "porpoise" :value 200 :type s)
   (:text "marine mammal" :value 250 :type s)
   (:text "baleen" :value 200 :type s)
   (:text "odontocete" :value 250 :type s)
   (:text "mysticete" :value 200 :type s)
   ;; Intelligence & Behavior
   (:text "whale intelligence" :value 350 :type s)
   (:text "cetacean cognition" :value 350 :type s)
   (:text "dolphin cognition" :value 300 :type s)
   (:text "echolocation" :value 300 :type s)
   (:text "bioacoustics" :value 300 :type s)
   (:text "marine acoustics" :value 300 :type s)
   (:text "whale song" :value 300 :type s)
   (:text "vocalization" :value 250 :type s)
   (:text "click train" :value 250 :type s)
   (:text "acoustic" :value 150 :type s)
   ;; Migration & Ecology
   (:text "migration pattern" :value 300 :type s)
   (:text "migratory" :value 200 :type s)
   (:text "pod" :value 200 :type s)
   (:text "whale population" :value 250 :type s)
   (:text "marine conservation" :value 200 :type s)
   (:text "ocean" :value 100 :type s)

   ;; ----------------------------------------
   ;; Pedagogy - STEAM & Math Education
   ;; ----------------------------------------
   (:text "mathematics education" :value 300 :type s)
   (:text "math education" :value 300 :type s)
   (:text "STEM education" :value 250 :type s)
   (:text "STEAM" :value 300 :type s)
   (:text "pedagogy" :value 250 :type s)
   (:text "teaching" :value 150 :type s)
   (:text "learning" :value 100 :type s)
   (:text "student" :value 100 :type s)
   (:text "classroom" :value 150 :type s)
   (:text "curriculum" :value 200 :type s)
   (:text "educational" :value 150 :type s)
   ;; Math-specific
   (:text "mathematical thinking" :value 300 :type s)
   (:text "problem solving" :value 200 :type s)
   (:text "proof" :value 150 :type s)
   (:text "mathematical reasoning" :value 250 :type s)
   (:text "numeracy" :value 200 :type s)
   (:text "algebra education" :value 250 :type s)
   (:text "geometry education" :value 250 :type s)
   (:text "calculus education" :value 250 :type s)
   ;; Methods
   (:text "active learning" :value 200 :type s)
   (:text "inquiry-based" :value 250 :type s)
   (:text "constructivism" :value 200 :type s)
   (:text "Montessori" :value 200 :type s)
   (:text "project-based" :value 200 :type s)

   ;; ----------------------------------------
   ;; Deprioritize
   ;; ----------------------------------------
   (:text "survey" :value -30 :type s)
   (:text "review article" :value -20 :type s)
   ;; Hide political/society topics
   (:text "politics" :value -500 :type s)
   (:text "political" :value -500 :type s)
   (:text "policy" :value -200 :type s)
   (:text "social media" :value -300 :type s)
   (:text "misinformation" :value -300 :type s)
   (:text "disinformation" :value -300 :type s)
   (:text "fake news" :value -400 :type s)
   (:text "election" :value -500 :type s)
   (:text "democracy" :value -400 :type s)
   (:text "governance" :value -300 :type s)
   (:text "regulation" :value -200 :type s)
   (:text "ethics" :value -100 :type s)
   (:text "bias" :value -50 :type s)
   (:text "fairness" :value -50 :type s))

 ;; ============================================================================
 ;; AUTHOR SCORING - Researchers to follow
 ;; ============================================================================
 ("authors"
  ;; LLM researchers
   (:text "Ilya Sutskever" :value 400 :type s)
   (:text "Andrej Karpathy" :value 350 :type s)
   (:text "Yoshua Bengio" :value 350 :type s)
   (:text "Yann LeCun" :value 350 :type s)
   (:text "Geoffrey Hinton" :value 350 :type s)
   (:text "Dario Amodei" :value 400 :type s)
   (:text "Chris Olah" :value 350 :type s)
   (:text "Jan Leike" :value 350 :type s)
   ;; Marine biology (add your followed researchers)
   ;; Pedagogy (add your followed researchers)
   )

 ;; ============================================================================
 ;; FEED SCORING - Prioritize by source
 ;; ============================================================================
 ("feed"
  ;; LLM feeds get boost (primary focus)
   (:text "cs.LG" :value 100 :type s :attr u)
   (:text "cs.CL" :value 100 :type s :attr u)
   (:text "cs.AI" :value 80 :type s :attr u)
   ;; Marine biology
   (:text "biorxiv" :value 50 :type s :attr u)
   (:text "plos" :value 50 :type s :attr u)
   (:text "nature" :value 60 :type s :attr u)
   ;; Pedagogy
   (:text "physics.ed-ph" :value 40 :type s :attr u)
   (:text "math.HO" :value 40 :type s :attr u))

 ;; ============================================================================
 ;; CONTENT/ABSTRACT SCORING
 ;; ============================================================================
 ("content"
  ;; LLM keywords in abstract
   (:text "state-of-the-art" :value 50 :type s)
   (:text "SOTA" :value 50 :type s)
   (:text "benchmark" :value 30 :type s)
   (:text "OpenAI" :value 50 :type s)
   (:text "Anthropic" :value 80 :type s)
   (:text "DeepMind" :value 50 :type s)
   ;; Marine biology
   (:text "Pacific Northwest" :value 100 :type s)
   (:text "Salish Sea" :value 100 :type s)
   (:text "Southern Resident" :value 150 :type s)
   ;; General
   (:text "novel" :value 30 :type s)
   (:text "breakthrough" :value 40 :type s)))
