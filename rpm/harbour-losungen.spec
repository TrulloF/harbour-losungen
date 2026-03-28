Name:       harbour-losungen
Summary:    Daily Losungen (Herrnhuter) Bible devotional reader
Version:    1.0
Release:    1
Group:      Qt/Qt
License:    GPLv3
URL:        https://github.com/TrulloF/harbour-losungen

Requires:   sailfishsilica-qt5 >= 0.10.9
Requires:   sailfish-components-pickers-qt5
Requires:   unzip

BuildRequires:  desktop-file-utils

%description
Losungen is a daily Bible devotional reader for the Herrnhuter Losungen.
Load the Losungen XML file and read the daily Old Testament (Losung)
and New Testament (Lehrtext) passages.

%prep
# Nothing to unpack - we build directly from the source tree

%build
# Compilation is handled by sfdk/qmake before rpmbuild runs

%install
rm -rf %{buildroot}

# Binary
mkdir -p %{buildroot}%{_bindir}
install -m 755 harbour-losungen %{buildroot}%{_bindir}/

# QML files
mkdir -p %{buildroot}%{_datadir}/%{name}/qml/cover
mkdir -p %{buildroot}%{_datadir}/%{name}/qml/pages
install -m 644 -p qml/%{name}.qml %{buildroot}%{_datadir}/%{name}/qml/
install -m 644 -p qml/cover/CoverPage.qml %{buildroot}%{_datadir}/%{name}/qml/cover/
install -m 644 -p qml/cover/%{name}.svg %{buildroot}%{_datadir}/%{name}/qml/cover/
install -m 644 -p qml/pages/FirstPage.qml %{buildroot}%{_datadir}/%{name}/qml/pages/
install -m 644 -p qml/pages/SecondPage.qml %{buildroot}%{_datadir}/%{name}/qml/pages/
install -m 644 -p qml/pages/LosungsdateiPage.qml %{buildroot}%{_datadir}/%{name}/qml/pages/

# Translations
mkdir -p %{buildroot}%{_datadir}/%{name}/translations
install -m 644 -p translations/%{name}-de.qm %{buildroot}%{_datadir}/%{name}/translations/

# Desktop file
mkdir -p %{buildroot}%{_datadir}/applications
install -m 644 -p %{name}.desktop %{buildroot}%{_datadir}/applications/

desktop-file-install --delete-original       \
  --dir %{buildroot}%{_datadir}/applications  \
   %{buildroot}%{_datadir}/applications/*.desktop

# Icons
for size in 86x86 108x108 128x128 172x172; do
    mkdir -p %{buildroot}%{_datadir}/icons/hicolor/${size}/apps
    install -m 644 -p icons/${size}/%{name}.png \
        %{buildroot}%{_datadir}/icons/hicolor/${size}/apps/
done

%files
%defattr(-,root,root,-)
%{_bindir}/%{name}
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png
