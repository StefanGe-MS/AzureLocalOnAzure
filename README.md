[README in English](https://github.com/StefanGe-MS/AzureLocalOnAzure/blob/main/README.en.md)

# Azure Local in Azure – selbst aufbauen und verstehen

Schritt für Schritt zum hyperkonvergenten Zwei-Knoten-Cluster im Connected-Mode – mit Nested Virtualization und ohne eigene Lab-Hardware.

> **Nur für Lab, Lernen und Demos:** Die hier beschriebene verschachtelte Azure-Local-Umgebung wird von Microsoft nicht unterstützt. Sie ist nicht für den produktiven Betrieb oder belastbare Leistungs- und Verfügbarkeitstests geeignet. Die bereitgestellten Azure-Ressourcen verursachen Kosten.

Die ausführliche [Schritt-für-Schritt-Anleitung als PDF](Azure_Local_Schritt_fuer_Schritt_Anleitung_v2.pdf) und die ergänzenden [PowerShell-Skripte](Scripts/) liegen in diesem Repository.

## Ein Hyper-V-Labor in Azure

Die Basis bildet eine Azure-VM mit Windows Server 2025, 16 vCPUs und 128 GiB Arbeitsspeicher. Darauf richten wir Hyper-V mit verschachtelter Virtualisierung (Nested Virtualization) ein. So können innerhalb der Azure-VM weitere virtuelle Maschinen ausgeführt werden.

Diese inneren VMs unterscheiden sich von regulär bereitgestellten Azure-VMs: Sie werden zunächst ausschließlich von Hyper-V verwaltet und sind nicht automatisch als eigene Azure-Ressourcen eingebunden. Betriebssysteminstallation, Konfiguration und Aktualisierung liegen in der eigenen Verantwortung. Aus Sicht der Gäste ähnelt die Umgebung einem Hyper-V-Server im eigenen Rechenzentrum. Je nach Netzwerkkonfiguration können sie auf das Internet, andere Lab-VMs oder erreichbare externe Systeme zugreifen.

Damit lassen sich auch Betriebssysteme und Konfigurationen erproben, die nicht als fertiges Azure-Image angeboten werden oder für den direkten Betrieb als Azure-VM nicht vorgesehen sind – sofern sie technisch unter Hyper-V lauffähig sind. Daraus entsteht allerdings keine automatische Supportfreigabe. Für eigene Experimente genügt es, die Anleitung bis zum betriebsbereiten Hyper-V-Host durchzuarbeiten; die anschließende Azure-Local-Installation ist ein konkreter Anwendungsfall dieser Plattform.

## Darauf bauen wir Azure Local auf

Für unser Azure-Local-Labor legen wir zwei Hyper-V-VMs an, starten sie vom Azure-Local-ISO und installieren die beiden Clusterknoten. Jeder Knoten bringt Rechenleistung, Arbeitsspeicher und virtuelle Datenträger mit. Storage Spaces Direct bündelt die Datenplatten zu einem gemeinsamen Speicherpool mit Redundanz über beide Knoten. So entsteht eine hyperkonvergente Umgebung, in der Compute und Storage auf denselben Knoten zusammengeführt werden.

Der Cluster wird im Connected-Mode bereitgestellt und über die Azure-angebundenen Verwaltungsverfahren betrieben. Darauf können kleine Test-Workloads ausgeführt, Verwaltungsabläufe kennengelernt sowie Demos und funktionale Proofs of Concept vorbereitet werden.

Um den Speicherbedarf in Azure zu begrenzen (und damit die fixen Kosten), verwenden wir dynamisch wachsende virtuelle Datenträger. Pro Clusterknoten ist eine Premium-SSD mit 512 GiB vorgesehen, auf der sechs virtuelle Datenplatten mit jeweils 1 TiB nomineller Kapazität liegen. Die VHDX-Dateien wachsen erst mit den geschriebenen Daten. Diese bewusste Überprovisionierung schafft natürlich keinen zusätzlichen Speicherplatz: Maßgeblich bleibt die tatsächlich verfügbare Kapazität. Für kleine Lab-Workloads wird sie ausreichen; bei größerem Bedarf müssen die Azure-Datenträger erweitert werden. Man sollte während des Betriebs im Blick behalten, wie viel Platz auf den Managed Disks der Azure-VM wirklich noch verfügbar ist.

## Selbst aufbauen statt nur fertig übernehmen

Mit Jumpstart [LocalBox](https://jumpstart.azure.com/azure_jumpstart_localbox) existiert bereits eine weitgehend automatisierte Azure-Local-Evaluierungsumgebung. Unser Ansatz setzt bewusst einen anderen Schwerpunkt: Man soll nicht nur mit dem fertigen Cluster arbeiten, sondern dessen Aufbau selbst nachvollziehen. Zudem verwenden wir einen kleineren Host als die derzeit für LocalBox vorgesehenen Größen mit 32 vCPUs.

Screenshots und detaillierte Erläuterungen führen in der PDF-Anleitung durch die einzelnen Schritte. Ergänzende PowerShell-Skripte übernehmen wiederkehrende, fehleranfällige Aufgaben, ohne deren Zweck zu verbergen. Gerade bei Netzwerk, Namensauflösung und Knotenvorbereitung können kleine Abweichungen später zu Validierungs- oder Installationsfehlern führen. Die Anleitung soll solche Stolperstellen vermeiden und zugleich zeigen, worauf es ankommt. Denn selbst durchgeführte und verstandene Schritte bleiben besser im Gedächtnis als eine vollständig automatisierte Bereitstellung.

## Anleitung und Skripte herunterladen

Sobald der äußere Windows-Server-Host **AZLHOST** gemäß PDF-Anleitung bereitgestellt und erreichbar ist, werden Anleitung und Skripte direkt auf diesem Host nach `C:\AZL` geklont. Aber das ist ja alles in der Anleitung beschrieben ;-)
