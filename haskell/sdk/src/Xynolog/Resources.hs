module Xynolog.Resources (getPrimaryRepresentation, getPrimaryMediaType, getResourceEntityTypes, decodeRepresentation) where

import Data.List (find)
import Data.Text (Text)
import Xynolog.Internal.Text (decodeRepresentation)
import Xynolog.Types

-- | The resource's display: the representation whose @rel@ says so.
getPrimaryRepresentation :: ResourceDescriptor -> Maybe Representation
getPrimaryRepresentation resource = find ((== Just RepresentationRelDisplay) . representationRel) $ case resourceDescriptorRepresentations resource of
  ResourceDescriptorRepresentationsRepresentation representation -> [representation]
  ResourceDescriptorRepresentationsList representations -> representations

getPrimaryMediaType :: ResourceDescriptor -> Maybe Text
getPrimaryMediaType = fmap representationMediaType . getPrimaryRepresentation

getResourceEntityTypes :: ResourceDescriptor -> [Text]
getResourceEntityTypes = maybe [] id . resourceDescriptorEntityTypes
