Name:       harbour-losungen
Summary:    Daily Losungen (Herrnhuter) Bible devotional reader
Version:    1.0.4
Release:    1
Group:      Qt/Qt
License:    GPLv3
URL:        https://github.com/TrulloF/harbour-losungen

Requires:   sailfishsilica-qt5 >= 0.10.9
Requires:   qt5-qtdeclarative-import-xmllistmodel

BuildRequires:  desktop-file-utils

%description
Losungen is a daily Bible devotional reader for the Herrnhuter Losungen.
Load the Losungen XML file and read the daily Old Testament (Losung)
and New Testament (Lehrtext) passages.

%prep
# Nothing to unpack - we build directly from the source tree

%build
%qmake5 harbour-losungen.pro
%make_build
lrelease harbour-losungen.pro

%define src_root %{_sourcedir}/..

%install
rm -rf %{buildroot}

# Binary (in build dir)
mkdir -p %{buildroot}%{_bindir}
install -m 755 harbour-losungen %{buildroot}%{_bindir}/

# QML files (in source dir)
mkdir -p %{buildroot}%{_datadir}/%{name}/qml/cover
mkdir -p %{buildroot}%{_datadir}/%{name}/qml/pages
install -m 644 -p %{src_root}/qml/%{name}.qml %{buildroot}%{_datadir}/%{name}/qml/
install -m 644 -p %{src_root}/qml/cover/CoverPage.qml %{buildroot}%{_datadir}/%{name}/qml/cover/
install -m 644 -p %{src_root}/qml/cover/%{name}.svg %{buildroot}%{_datadir}/%{name}/qml/cover/
install -m 644 -p %{src_root}/qml/pages/FirstPage.qml %{buildroot}%{_datadir}/%{name}/qml/pages/
install -m 644 -p %{src_root}/qml/pages/SecondPage.qml %{buildroot}%{_datadir}/%{name}/qml/pages/

# Translations
mkdir -p %{buildroot}%{_datadir}/%{name}/translations
install -m 644 -p %{src_root}/translations/%{name}-*.qm %{buildroot}%{_datadir}/%{name}/translations/

# Desktop file (in source dir)
mkdir -p %{buildroot}%{_datadir}/applications
install -m 644 -p %{src_root}/%{name}.desktop %{buildroot}%{_datadir}/applications/

desktop-file-install --delete-original       \
  --dir %{buildroot}%{_datadir}/applications  \
   %{buildroot}%{_datadir}/applications/*.desktop

# Icons (in source dir)
for size in 86x86 108x108 128x128 172x172; do
    mkdir -p %{buildroot}%{_datadir}/icons/hicolor/${size}/apps
    install -m 644 -p %{src_root}/icons/${size}/%{name}.png \
        %{buildroot}%{_datadir}/icons/hicolor/${size}/apps/
done


%files
%defattr(-,root,root,-)
%{_bindir}/%{name}
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png
