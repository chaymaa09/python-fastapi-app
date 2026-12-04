# Réponses aux questions du TP-06
## Q1
GitHub Actions lit le fichier GITHUB_ENV à la fin de la step qui l'a modifié puis il injecte les variables dans l'environnement des steps suivantes, donc la step actuelle ne voit donc pas immédiatement les variables qu'elle vient d'écrire.

## Q2
Dans le job verify-env, la variable APP_NAME n'est pas définie dans ce job, donc GITHUB_ENV possède une portée limitée au job dans lequel la variable est définie. Il permet de partager des variables entre les différentes steps d'un même job, mais pas directement entre plusieurs jobs.

## Q3
L'opérateur > remplace le contenu existant du fichier, tandis que >> ajoute du contenu à la fin du fichier. Donc, si deux outputs sont définis successivement avec >, le deuxième va écraser le premier.

## Q4
Parce que GITHUB_ENV permet uniquement de transmettre des variables d'environnement entre les steps d'un même job et il ne permet pas de partager directement des variables entre différents jobs, alors que GITHUB_OUTPUT permet de transmettre explicitement des données entre plusieurs jobs.

## Q5
GitHub Actions considère que le job deploy ne dépend pas du job buildet les deux jobs peuvent donc s'exécuter en parallèle et par conséquent, le contexte needs.build.outputs  ne sera pas disponible car build n'est plus une dépendance directe de deploy.  


# Réponses aux questions du TP-07
## Q1
actions/checkout fonctionne avec des valeurs par défaut pertinentes, alors que actions/setup-node nécessite de savoir quelle version de Node.js installer. with sert à passer les paramètres (inputs) à l'action et installer un environnement Node.js spécifique sur la machine virtuelle.

## Q2
Car chaque job s'exécute dans un environnement d'exécution indépendant, alors les fichiers créés dans le job build ne sont donc pas automatiquement disponibles dans le job verify  donc il faut utiliser upload-artifact pour sauvegarder le fichier et download-artifact pour le récupérer dans l'autre job.  

## Q6
Une action locale est stockée dans le dépôt GitHub et pour pouvoir l'utiliser, ses fichiers doivent être présents dans l'espace de travail de la machine virtuelle.
Alors actions/checkout permet de récupérer le contenu du dépôt et donc de rendre accessible le fichier .github/actions/build-info/action.yml.

## Q7
chaque step utilisant run doit préciser explicitement le shell à utiliser.
Cela permet à GitHub Actions de savoir avec quel interpréteur exécuter les commandes.

# Réponses aux questions du TP-08
## Q1
la matrice combine 2 systèmes d'exploitation avec 3 versions de Python, ce qui donne 6 combinaisons possibles. Donc 6 jobs seront créés et exécutés en parallèle.
Les combinaisons sont :
- Ubuntu / Python 3.11
- Ubuntu / Python 3.12
- Ubuntu / Python 3.13
- Windows / Python 3.11
- Windows / Python 3.12
- Windows / Python 3.13

## Q2
6 jobs au total, les 6 combinaisons initiales moins la combinaison Windows/Python 3.11, puis ajout de Ubuntu/Python 3.14.

## Q3
Si on tente d'exclure Python 3.14 dans exclude, cette exclusion ne supprimera pas la combinaison ajoutée par include car GitHub Actions applique exclude avant include. La combinaison Python 3.14 sera donc ajoutée après l'exclusion.

## Q4
- Avec fail-fast= true : 
un seul job a échoué : Ubuntu avec Python 3.13. 
Les cinq autres jobs ont été annulés à la suite de cet échec. Aucun job n'a été marqué comme réussi sur cette exécution.

- Avec fail-fast= false :
2 jobs ont échoué : windows avec Python 3.13 et Windows avec Python 3.12. les jobs ubuntu ont réussi. 
Donc 4 jobs ont été marqués comme réussis sur cette exécution.

lorsque l'objectif est d'arrêter les traitements dès qu'une erreur importante apparaît pour gagner du temps et de réduire les coûts d'exécution, fail-fast: truepermet à annuler les autres jobs de la matrice qui sont encore en cours ou en attente dès qu'un job échoue.
pour les tests de compatibilité multi-plateformes et diagnostics complets sur toutes les configurations, fail-fast:false permet aux jobs continuent leur exécution, même si certains échouent.

## Q5
max parallel permet de :
- limiter le nombre de jobs simultanés et de contrôler la consommation des ressources et des runners GitHub Actions.

- éviter de lancer trop de jobs simultanément pour réduire la surcharge de l'infrastructure CI/CD et de mieux répartir les ressources disponibles.

# Réponses aux questions du TP-06 Déploiement continu (CD) d'une API FastAPI sur OpenShift
# Q1
kind utilisé dans GitHub Actions est éphémère car il est créé au début du workflow et supprimé à la fin de son exécution, il ne permet pas de vérifier qu'une application reste accessible après l'exécution du workflow. OpenShift Developer Sandbox fournit un environnement Kubernetes distant et persistant, avec une URL publique.

# Q2
Le kubeconfig contient des informations sensibles d'authentification (token), donc il doit être stocké dans un secret GitHub et non dans le dépôt. Un secret est destiné aux données confidentielles et sa valeur est masquée dans les logs, tandis qu'une variable sert à stocker des paramètres non sensibles comme le nom du namespace.

# Q3 
Le fichier est copié avant l'installation des dépendances pour profiter du cache Docker, donc une modification du code ne nécessite pas de réinstaller toutes les dépendances.

# Q4
L'utilisateur appuser permet d'exécuter le conteneur avec des privilèges limités au lieu de root, cela réduit les risques de sécurité. C'est aussi important dans OpenShift car il applique des règles de sécurité plus strictes pour éviter l'exécution de conteneurs avec des privilèges administrateur.

# Q5
Le job k8s-validate détecte les erreurs de structure dans les manifestes Kubernetes grâce à kubeconform, cela évite d'envoyer des configurations incorrectes au cluster et de provoquer des erreurs de déploiement, donc c'est mieux de les détecter avant le déploiement pour réduire les risques et éviter des interruptions de service.

# Q6
github.event.workflow_run.head_sha permet de récupérer exactement le commit qui a déclenché la CI, pour que le CD puisse s'assurer d'utiliser la bonne version du code. sans sha, le CD pourrait récupérer un commit plus récent si un autre push arrivait pendant son exécution.

# Q7
Le tag SHA permet d'identifier précisément chaque version de l'image et facilite le retour arrière, alors que le tag latest permet de désigner la dernière image publiée, c'est pratique quand on veut toujours utiliser la version la plus récente, mais cela peut poser des problèmes si une nouvelle version introduit des bugs ou des changements inattendus. Le tag SHA est donc plus stable pour le déploiement en production.

# Q8 
id: meta donne un identifiant à cette étape pour pouvoir récupérer ses outputs puis on écrit la valeur dans $GITHUB_OUTPUT pour qu'on puisee faire passer les variables entre les steps, ensuite, au niveau du job docker-build-push, elle est exposée sous le nom image_tag grâce au mot-clé outputs. Enfin, un autre job peut récupérer cette valeur en déclarant needs: docker-build-push, puis en utilisant needs.docker-build-push.outputs.image_tag.

# Q9
- terraform validate vérifie la cohérence syntaxique de la configuration sans accéder au cluster. 
- terraform plan prépare les changements en comparant la configuration à l'état connu et à la réalité des ressources
c'est terraform plan qui nécessite l'accès au cluster avec le provider Kubernetes.

# Q10
-auto-approve permet à GitHub Actions d'appliquer les changements sans attendre une confirmation interactive. 
Le fichier de plan généré avec terraform plan -out=tfplan est un garde-fou, car Terraform applique précisément le plan préparé.

# Q11
C'est parce que le state de terraform a disparu, donc il a oublié qu'il avait déjà créé la ConfigMap, alors il a essayé de la recréer, ce qui a entraîné une erreur. Le state contient les informations qui permettent de suivre les ressources gérées et leur correspondance avec la configuration Terraform.

# Q12
Il est stocké dans un Secret Kubernetes du namespace OpenShift grâce au backend kubernetes, ce qui permet de sécuriser les informations sensibles, il peut contenir des informations sur l'infrastructure.

# Q13
- La readinessProbe vérifie si l'application est prête à recevoir des requêtes, et si elle échoue, Kubernetes retire temporairement le Pod des endpoints du Service afin qu'il ne reçoive plus de trafic.
c'est celui qui empêche un Pod défectueux de recevoir du trafic.
- La livenessProbe vérifie si le conteneur fonctionne toujours. Si elle échoue de manière répétée, Kubernetes redémarre le conteneur.

# Q14
Il signifie que Kubernetes ne doit supprimer aucun Pod disponible avant qu'un nouveau Pod soit prêt, donc on conserve le nombre deux Pods disponibles pendant un déploiement progressif et on limite les interruptions de service pour les utilisateurs.

# Q15
Le job k8s-deploy doit récupérer le tag de l'image Docker grâce à  needs.docker-build-push.outputs.image_tag donc même si terraform-infra dépend déjà de docker-build-push, cette dépendance indirecte ne permet pas à k8s-deploy d'accéder directement aux outputs du job Docker. 

# Q16
- Service :  fournit une adresse réseau interne et stable permettant de communiquer avec les Pods, même lorsque leurs adresses IP changent.

- Route : route OpenShift expose ce Service à l'extérieur du cluster grâce à une URL publique accessible depuis un navigateur.

Donc, le Service assure la communication interne avec les Pods, tandis que la Route permet aux utilisateurs externes d'accéder à l'application.


# Q17
La première Route ne contenait aucune configuration TLS, elle pouvait donc traiter les requêtes HTTP, mais pas les connexions HTTPS. Le problème ne venait pas des Pods ni de FastAPI, mais de la configuration de la Route.

# tableau - partie 8
| Élément | Commande / endroit | Valeur « avant » | Valeur « après » |
| :--- | :--- | :--- | :--- |
| **Message de l'API** | `curl https://<HOST>/` | `{"message":"the server is now active"}` | `{"message":"Bonjour de Chaymaa - version 2"}` |
| **Tag de l'image déployée** | `oc get deployment fastapi-deployment -n chaymaa09-dev -o jsonpath='{.spec.template.spec.containers[0].image}'` | `chaymaa04/fastapi-app:6e4ecc9` | `chaymaa04/fastapi-app:0394f9d` |
| **Noms des pods** | `oc get pods -n chaymaa09-dev` | `fastapi-deployment-55f9d559fd-bfzs6`<br>`fastapi-deployment-55f9d559fd-x7d5b` | `fastapi-deployment-59b7b486d6-9nxm7`<br>`fastapi-deployment-59b7b486d6-ztf76` |
| **Historique des révisions** | `oc rollout history deployment/fastapi-deployment -n chaymaa09-dev` | `deployment.apps/fastapi-deployment`<br>`REVISION  CHANGE-CAUSE`<br>`1         <none>`<br>`2         <none>`<br>`4         <none>`<br>`6         <none>`<br>`8         <none>`<br>`10        <none>`<br>`12        <none>`<br>`14        <none>`<br>`15        <none>`<br>`16        <none>` | `deployment.apps/fastapi-deployment`<br>`REVISION  CHANGE-CAUSE`<br>`2         <none>`<br>`4         <none>`<br>`6         <none>`<br>`8         <none>`<br>`10        <none>`<br>`12        <none>`<br>`14        <none>`<br>`16        <none>`<br>`18        <none>`<br>`21        <none>`<br>`22        <none>` |


# Q18
il utilise le déclencheur workflow_run, qui s'exécute lorsque le workflow CI est terminé, même si celui-ci a échoué. Cependant, ses jobs ne s'exécutent que si la CI a réussi, et c'est pour ca CD apparaît dans GitHub Actions, mais ses jobs sont ignorés.

# Q19
Les variables d'une ConfigMap sont chargées au démarrage du conteneur donc lorsque Terraform modifie la ConfigMap, les conteneurs déjà en fonctionnement conservent leurs anciennes valeurs et le nouveau titre ne devient visible qu'à l'issue du redémarrage ou du remplacement des Pods.


# Q20.
Si les nouveaux Pods ne deviennent pas prêts dans le délai de 120 secondes, la commande kubectl rollout status échoue et le job Kubernetes du workflow CD devient rouge, mais les utilisateurs ne voient pas l'erreur car Kubernetes conserve les anciens Pods disponibles pendant la mise à jour grâce à maxUnavailable: 0 et à la readinessProbe, cela veut dire que le trafic continue donc d'être dirigé vers les Pods fonctionnels.

# Q21. 
La commande oc rollout undo restaure la précédente révision du deploiement directement dans OpenShift, mais elle ne modifie pas le code source dans le dépôt GitHub, donc il faut annuler également le commit défectueux avec :
- git revert HEAD
- git push origin main
pour corriger le code et d'éviter que la prochaine exécution du pipeline redéploie la meme version.

# Lien d'app
- https://fastapi-route-chaymaa09-dev.apps.rm2.thpm.p1.openshiftapps.com/

# Lien dockerhub
- https://hub.docker.com/r/chaymaa04/fastapi-app