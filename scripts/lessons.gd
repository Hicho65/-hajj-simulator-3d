extends RefCounted

const PROFILES := ["Ohne Auswahl","Hanafitisch","Malikitisch","Schafiitisch","Hanbalitisch"]
const HEAD := [
    "Wir zeigen das Wischen über den ganzen Kopf. Die Schulen unterscheiden sich beim Mindestumfang.",
    "Hanafitisch gilt ein Viertel des Kopfes als Mindestmaß. Hier siehst du die vollständige Bewegung.",
    "Wische über den ganzen Kopf. Reibe die gewaschenen Körperteile mit der Hand und wasche ohne längere Unterbrechung.",
    "Es genügt das Wischen über einen Teil des Kopfes. Achte auf die Reihenfolge der vorgeschriebenen Schritte.",
    "Wische über den ganzen Kopf und die Ohren. Achte auf Reihenfolge und einen zusammenhängenden Ablauf."
]
const HAND := [
    "Hier liegt die rechte Hand über der linken. Andere Haltungen sind möglich.",
    "Der Mann legt hier die rechte Hand über die linke unterhalb des Nabels.",
    "Hier siehst du Sadl, die Arme ruhen seitlich. Auch innerhalb der Schule gibt es weitere Auffassungen.",
    "Hier liegt die rechte Hand über der linken zwischen Brust und Nabel.",
    "Die rechte Hand liegt über der linken. Zur genauen Höhe gibt es mehrere Überlieferungen."
]
const WUDU := [
    ["stand","Vorbereitung","Fasse im Herzen die Absicht zur Gebetswaschung. Entferne alles, was Wasser von der Haut fernhält. Beginne mit Bismillah.","Die Wiederholungen zeigen eine verbreitete Praxis. Die Animation läuft als Schleife und zählt nicht mit."],
    ["hands","Hände","Wasche beide Hände bis einschließlich der Handgelenke. Reibe auch zwischen den Fingern.","Im Beispiel dreimal. Blau zeigt, wo das Wasser hinkommt."],
    ["mouth","Mund","Nimm mit der rechten Hand Wasser in den Mund. Spüle und spucke es wieder aus.","Im Beispiel dreimal. Verwende frisches Wasser."],
    ["nose","Nase","Ziehe etwas Wasser vorsichtig in die Nase. Schnäuze es mit Hilfe der linken Hand wieder aus.","Im Beispiel dreimal. Beim Fasten besonders vorsichtig sein."],
    ["face","Gesicht","Wasche das ganze Gesicht vom üblichen Haaransatz bis zum Kinn und von Ohr zu Ohr. Erneuere die Absicht im Herzen beim ersten Waschen des Gesichts.","Im Beispiel dreimal. Achte auch auf die Ränder des Gesichts."],
    ["armR","Rechter Arm","Wasche von den Fingerspitzen bis über den rechten Ellenbogen. Verteile das Wasser mit der linken Hand rund um den Arm.","Dreimal im Beispiel. Die Hand gehört dazu, auch wenn sie schon nass war."],
    ["armL","Linker Arm","Wasche nun die linke Hand und den ganzen Unterarm einschließlich des Ellenbogens.","Im Beispiel dreimal. Achte auch auf die Unterseite."],
    ["head","Kopf wischen","Streiche mit nassen Händen vom vorderen Haaransatz bis zum Nacken und wieder zurück. Hier zeigen wir einen Durchgang.",""],
    ["ears","Ohren","Wische die Ohrmuscheln mit feuchten Zeigefingern innen und mit den Daumen außen ab.","Im Beispiel einmal. Die Figur zeigt die Position der Hände vereinfacht."],
    ["footR","Rechter Fuß","Wasche den rechten Fuß einschließlich beider Knöchel. Verteile das Wasser auch an der Ferse, auf der Sohle und zwischen den Zehen.","Im Beispiel dreimal. Die Sitzgelegenheit ist nur eine Hilfe."],
    ["footL","Linker Fuß","Wasche den linken Fuß ebenso gründlich bis einschließlich beider Knöchel. Prüfe, ob noch Stellen trocken sind.","Im Beispiel dreimal. Damit endet diese Wudu-Übung."]
]
const GHUSL := [
    ["stand","Ganzkörperwaschung","Fasse die Absicht für Ghusl. Sorge für Privatsphäre. Vor dem Ihram ist Ghusl eine empfohlene Vorbereitung.","Die Figur bleibt bekleidet. Die blauen Tropfen markieren nur die Bereiche. Das Wasser muss die Haut erreichen."],
    ["hands","Erste Reinigung","Wasche die Hände. Reinige den Intimbereich mit der linken Hand und entferne Verunreinigungen. Reinige danach deine Hände.","Die intime Reinigung wird aus Respekt vor der Privatsphäre ausgelassen."],
    ["roots","Haarwurzeln","Fahre mit nassen Fingern durch das Haar bis zur Kopfhaut. Achte darauf, dass das Wasser die Haarwurzeln erreicht.","Die folgenden Schritte gehören wieder zur Ganzkörperwaschung."],
    ["pour","Kopf übergießen","Gieße dreimal Wasser über deinen Kopf. Benetze Haare und Kopfhaut vollständig.","Die Schleife zeigt die Stelle, nicht die Anzahl."],
    ["bodyR","Rechte Körperhälfte","Wasche die rechte Seite. Verteile das Wasser mit der Hand, auch unter dem Arm und am Rücken.","Denke an Hautfalten, Nabel und die Bereiche hinter den Ohren."],
    ["bodyL","Linke Körperhälfte","Wasche die linke Seite. Verteile das Wasser über den ganzen Körper bis zu den Füßen. Prüfe, ob eine Stelle trocken geblieben ist.","Dies ist eine mögliche Reihenfolge mit vollständigem Wudu vor dem Übergießen."]
]
const RULES := [
    ["stand","Was die Übung abdeckt","Du siehst eine Umra und auf Wunsch danach den Hadsch als Tamattu. Strecken, Zeiten und Orte sind verkürzt. Die Figur zeigt ein männliches Beispiel.","Das Profil ändert einzelne Lernhinweise und die Handhaltung. Es entscheidet nicht über die Gültigkeit. Kläre Sonderfälle mit einer qualifizierten Lehrperson."],
    ["stand","Miqat und Ihram","Bereite dich vor der Miqat-Grenze vor. Fasse rechtzeitig die Absicht für die Umra und sprich die Talbiya. Die Kleidung allein ist noch kein Ihram.","Männer tragen im Beispiel zwei Tücher. Frauen tragen bedeckende Kleidung, keine speziellen weißen Tücher. Für Gesicht und Hände gelten eigene Regeln."],
    ["stand","Während des Ihram","Vermeide Parfüm, das absichtliche Entfernen von Haaren oder Nägeln, sexuelle Handlungen und die Jagd auf Landwild. Vermeide Streit.","Das sind Beispiele. Kläre bei Krankheit, Versehen oder einer nötigen Ausnahme das Vorgehen mit deiner Reiseleitung."],
    ["stand","Tawaf","Beginne auf Höhe des Schwarzen Steins. Gehe siebenmal mit der Kaaba zu deiner Linken um sie herum, auch außerhalb des Hijr. Die Runde endet wieder auf Höhe des Steins.","Dränge niemanden. Ein Zeichen aus der Entfernung genügt. Bete danach zwei Rakʿat an einem freien Platz und trinke Zamzam."],
    ["stand","Sa’i und Umra","Gehe von Safa nach Marwa. Das ist eine Strecke. Der Rückweg zählt als zweite. Nach sieben Strecken endest du bei Marwa. Zwischen den grünen Markierungen bewegen sich Männer zügiger, wenn es sicher ist.","Zum Abschluss der Umra kürzen Männer die Haare oder rasieren sie. Frauen kürzen die Spitzen. Bei Tamattu beginnt später ein neuer Ihram."],
    ["stand","Mina und Arafat","Am 8. Dhul-Hiddscha beginnt im Beispiel der Ihram für Hadsch. Nach der Nacht in Mina geht es am 9. nach Arafat. Bleibe im ausgewiesenen Gebiet und widme dich dem Bittgebet.","Der Berg muss nicht bestiegen werden. Im Beispiel geht es nach Sonnenuntergang weiter nach Muzdalifa."],
    ["stand","Muzdalifa und Eid","In Muzdalifa folgen Maghrib, Ischa und die Nachtruhe. Am 10. wirfst du sieben kleine Steine einzeln an der großen Jamra. Sprich bei jedem Wurf Allahu akbar.","Die Steine sollen ins Becken fallen. Im Tamattu-Beispiel folgen Hady, Haare, Tawaf al-Ifada und Sa’i. Besprich die Stufen der Lösung vom Ihram vorab."],
    ["stand","Tage in Mina","Am 11. und 12. übst du nach dem Sonnenhöchststand an der kleinen, mittleren und großen Jamra je sieben Würfe. Halte dich vor Ort an die zugewiesenen Zeiten und Wege.","Wer länger bleibt, wirft auch am 13. Die Abreise am 12. hat Bedingungen. Zum Abschluss folgt hier der Abschieds-Tawaf. Ausnahmen sind nicht simuliert."],
    ["stand","Zum Nachlesen","Waschung · Koran 5,6 und Sahih al-Bukhari 159 und 248. Gebet · Islamic Relief UK, How to Pray Salah. Rechtsschulen · Differences in Fiqh Made Easy, Kapitel über Reinheit und Gebet.","Pilgerreise · Muslim Hands, An Interactive Guide to Umrah and Hajj. Links stehen in der README. Die Darstellung ist noch nicht fachlich abgenommen."]
]

static func pages(course: int, school: int) -> Array:
    var washing := WUDU.duplicate(true)
    washing[7][3] = HEAD[school]
    if course==0:
        return washing
    if course==1:
        washing[0][1] = "Nun folgt Wudu"
        washing[0][2] = "Führe jetzt die Gebetswaschung aus. Die nächsten Schritte zeigen dir den gesamten Ablauf mit Mund und Nase."
        washing[-1][3] = "Nun geht es mit dem Kopf und dem ganzen Körper weiter."
        return GHUSL.slice(0,2)+washing+GHUSL.slice(2)
    if course==3:
        return RULES
    var prayer := [
        ["stand","Vor dem Gebet","Prüfe Reinheit, Kleidung und Gebetsplatz. Richte dich zur Qibla aus. Fasse im Herzen die Absicht für das Gebet.","Beispiel für zwei Rakʿat allein. Die kurzen Sprechhilfen ersetzen keine vollständige Rezitation. Nimm dir für jede Haltung Zeit."],
        ["raise","Eröffnung","Hebe die Hände etwa bis zu den Schultern oder Ohren, die Handflächen nach vorn. Sprich den Eröffnungstakbir.","Allahu akbar · Allah ist größer."]
    ]
    for n in [1,2]:
        var prefix := "%d  ·  " % n
        prayer.append_array([
            ["fold",prefix+"Stehen","Stehe ruhig. "+HAND[school],"Rezitiere die Fatiha und danach zum Beispiel eine kurze Sure. In der zweiten Rakʿa stehst du mit dem Takbir wieder auf." if n==2 else "Rezitiere nach der Eröffnung die Fatiha und anschließend zum Beispiel eine kurze Sure."],
            ["bow",prefix+"Rukuʿ","Sprich Allahu akbar und verbeuge dich. Lege die Hände auf die Knie. Halte den Rücken gerade und den Kopf in Verlängerung des Rückens.","Zum Beispiel dreimal Subhana rabbiya l-ʿazim · Gepriesen sei mein erhabener Herr."],
            ["stand",prefix+"Aufrichten","Richte dich ganz auf. Bleibe einen Moment ruhig stehen.","Beim Aufrichten Samiʿa Allahu liman hamidah. Im Stehen Rabbana wa laka l-hamd."],
            ["down",prefix+"Erster Sudschud","Gehe mit Allahu akbar in die Niederwerfung. Stirn und Nase, beide Handflächen, beide Knie und die Zehen beider Füße berühren den Boden.","Zum Beispiel dreimal Subhana rabbiya l-aʿla · Gepriesen sei mein höchster Herr."],
            ["sit",prefix+"Zwischensitz","Hebe dich mit Allahu akbar in den Sitz. Lege die Hände auf die Oberschenkel. Halte kurz inne.","Rabbi ghfir li · Mein Herr, vergib mir."],
            ["down",prefix+"Zweiter Sudschud","Gehe mit Allahu akbar erneut in die Niederwerfung. Halte die Unterarme vom Boden ab. Bleibe ruhig in der Haltung.","Wiederhole den Lobpreis. Damit hast du beide Niederwerfungen dieser Rakʿa geübt."]
        ])
    prayer.append_array([
        ["sit","Abschlusssitz","Richte dich mit Allahu akbar zum Sitzen auf. Rezitiere den Taschahhud und die Segenswünsche für den Propheten. Danach kannst du ein Bittgebet sprechen.","Der Taschahhud beginnt mit At-tahiyyatu lillah. Die genaue Finger- und Fußstellung variiert und ist hier vereinfacht."],
        ["right","Friedensgruß rechts","Wende den Kopf nach rechts und sprich den Friedensgruß.","As-salamu ʿalaykum wa rahmatullah · Friede und Allahs Barmherzigkeit seien mit euch."],
        ["left","Friedensgruß links","Hier folgt ein zweiter Gruß nach links. Damit endet dieses Gebetsbeispiel.","As-salamu ʿalaykum wa rahmatullah. Die Zahl der Grüße kann je nach Schule und Gebetssituation abweichen."]
    ])
    return prayer

# One check for each reference card. The learner can retry without losing progress.
const CHECKS := [
    ["Welche Hadsch-Form übst du hier?","Ifrad","Tamattu",1,"Bei Tamattu übst du zuerst eine Umra und später den Hadsch mit neuem Ihram."],
    ["Reicht das Anziehen der Tücher für den Eintritt in den Ihram?","Ja, die Kleidung genügt.","Nein, die Absicht gehört dazu.",1,"Die Tücher allein sind noch kein Eintritt in den Ihram."],
    ["Was solltest du im Ihram vermeiden?","Parfüm auftragen","Zamzam trinken",0,"Verwende im Ihram kein Parfüm."],
    ["Auf welcher Seite bleibt die Kaaba beim Tawaf?","Auf meiner linken Seite","Auf meiner rechten Seite",0,"Beim Gehen bleibt die Kaaba links. Dränge dich nicht zum Stein."],
    ["Du bist von Safa nach Marwa und zurück gegangen. Wie viele Strecken waren das?","Eine Strecke","Zwei Strecken",1,"Jeder Weg zählt einzeln. Nach sieben Strecken stehst du bei Marwa."],
    ["Musst du für den Aufenthalt in Arafat den Berg besteigen?","Nein","Ja",0,"Entscheidend ist der Aufenthalt im Gebiet von Arafat zur vorgesehenen Zeit."],
    ["Wie wirfst du an der großen Jamra am 10. Tag?","Alle Steine gleichzeitig","Sieben Steine einzeln",1,"Wirf jeden Stein einzeln in das Becken."],
    ["Wo beginnst du am 11. Tag?","An der kleinen Jamra","An der großen Jamra",0,"Die Reihenfolge ist klein, mittel, groß."],
    ["Kann diese Übung bestätigen, dass meine Pilgerfahrt gültig ist?","Nein","Ja",0,"Die App hilft beim Einüben. Persönliche Fragen gehören zu einer qualifizierten Lehrperson."]
]
